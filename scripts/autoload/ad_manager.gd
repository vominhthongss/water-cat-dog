class_name AdManagerNode
extends Node

## Lớp bọc Google AdMob (plugin "AdMob" của Poing Studios v5.1.0, Godot 4.5+; nằm ở addons/admob).
##
## Thiết kế (theo chuẩn lofi-garden):
## - KHÔNG tham chiếu trực tiếp class của plugin => project vẫn chạy/biên dịch sạch
##   khi chưa cài plugin hoặc bản Web (bỏ addons/). Các class được nạp động qua global class list.
## - Chưa có plugin + bản debug: giả lập quảng cáo để test luồng thưởng.
## - Quảng cáo tối ưu cho game FPS chiến thuật màn hình ngang (Landscape):
##     * Rewarded (chủ lực — người chơi tự nguyện chọn): nhận tiếp tế +$1500 trong Kho Vũ Khí (Buy Menu)
##       và tùy chọn +$1500 khởi đầu trận kế tiếp ở màn hình Game Over.
##     * Interstitial (phụ trợ có kiểm soát): chỉ ở điểm dừng tự nhiên sau kết thúc trận (Chơi lại / Về menu từ Game Over),
##       tuyệt đối không chèn giữa các hiệp đấu. Giới hạn chặt (2 phút đầu không hiện, cách nhau >= 3 phút, tối đa 6 lần/phiên).
## - Xin consent (UMP / GDPR) trước khi khởi tạo SDK.
## - iOS ATT (App Tracking Transparency): hộp thoại "Cho phép theo dõi?" do UMP SDK tự bật
##   (AdMob > Quyền riêng tư và thông báo > tạo thông báo "IDFA explainer" và Publish). Khi người chơi
##   chưa trả lời ATT, UMP trả trạng thái REQUIRED => form giải thích + hộp thoại ATT hiện TRƯỚC khi
##   khởi tạo SDK quảng cáo. Plugin đã link AppTrackingTransparency.framework; Info.plist đã có
##   NSUserTrackingUsageDescription (export_presets.cfg). Hướng dẫn: store/privacy_declarations.md.

signal rewarded_finished(tag: String, earned: bool)
signal privacy_options_changed
signal status_message(message: String)

## ID quảng cáo test hay thật: tự chọn theo loại bản build (xem use_test_ids()).
##   - Chạy trong editor / bản export có tick "Export With Debug" -> quảng cáo TEST (an toàn khi tự chơi thử,
##     bấm nhầm không sao; AdMob có thể khóa tài khoản nếu bấm quảng cáo thật của chính mình).
##   - Bản export release (bỏ tick "Export With Debug", bản nộp store) -> quảng cáo THẬT trong PROD_IDS.
## Muốn bản release vẫn chạy quảng cáo test (vd gửi bạn bè thử qua TestFlight / thử nghiệm kín) thì đổi thành true.
const FORCE_TEST_IDS: bool = false
## Mức nội dung quảng cáo cao nhất được phép: "G", "PG", "T" (thiếu niên — hợp FPS chiến thuật), "MA".
const MAX_AD_CONTENT_RATING: String = "T"
const INTERSTITIAL_MIN_INTERVAL: float = 180.0 # giây giữa 2 lần interstitial (3 phút)
const INTERSTITIAL_SESSION_GRACE: float = 120.0 # 2 phút đầu phiên không hiện interstitial
const INTERSTITIAL_MAX_PER_SESSION: int = 6


const TEST_IDS: Dictionary = {
	"Android": {
		"interstitial": "ca-app-pub-3940256099942544/1033173712",
		"rewarded": "ca-app-pub-3940256099942544/5224354917",
	},
	"iOS": {
		"interstitial": "ca-app-pub-3940256099942544/4411468910",
		"rewarded": "ca-app-pub-3940256099942544/1712485313",
	},
}

## Ad Unit ID thật trong AdMob console của Water Cat Dog (bản release dùng bảng này).
const PROD_IDS: Dictionary = {
	"Android": {
		"interstitial": "ca-app-pub-4353954491556133/7619099475",
		"rewarded": "ca-app-pub-4353954491556133/4992936137",
	},
	"iOS": {
		"interstitial": "ca-app-pub-4353954491556133/8382350953",
		"rewarded": "ca-app-pub-4353954491556133/3669467367",
	},
}


## true = dùng TEST_IDS. Bản debug (editor, "Export With Debug") luôn dùng quảng cáo test.
static func use_test_ids() -> bool:
	return FORCE_TEST_IDS or OS.is_debug_build()


var _classes: Dictionary = {}
var _plugin_ok: bool = false
var _initialized: bool = false
var _sdk_ready: bool = false
var _interstitial: Variant = null
var _rewarded: Variant = null
var _loading_interstitial: bool = false
var _loading_rewarded: bool = false
var _reward_tag: String = ""
var _reward_earned: bool = false
var _reward_callback: Callable = Callable()
var _session_start: float = 0.0
var _last_interstitial: float = -99999.0
var _interstitial_count: int = 0
var _consent_form: Variant = null
# Dedicated strong references for active AdMob listeners/loaders (replaces unbounded _keep_alive array to prevent leaks)
var _init_listener: Variant = null
var _rewarded_loader: Variant = null
var _rewarded_load_cb: Variant = null
var _rewarded_fs_cb: Variant = null
var _rewarded_earn_listener: Variant = null
var _interstitial_loader: Variant = null
var _interstitial_load_cb: Variant = null
var _interstitial_fs_cb: Variant = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_session_start = _t()
	_plugin_ok = _detect_plugin()
	if _plugin_ok:
		_start_consent_flow()
	else:
		if DisplayServer.get_name() != "headless":
			print("[AdManager] Chưa có plugin AdMob hoặc không chạy trên mobile -> chế độ giả lập.")


func _start_consent_flow() -> void:
	if OS.get_name() == "iOS":
		# Chờ ngắn để UIApplication đạt trạng thái Active trước khi iOS 15+ hiện hộp thoại ATT.
		await get_tree().create_timer(0.6).timeout
	_request_consent()


func _t() -> float:
	return Time.get_ticks_msec() / 1000.0


func _audio() -> TacticalAudioManager:
	return get_node_or_null("/root/TacticalAudio") as TacticalAudioManager


func _set_ad_audio_mute(muted_for_ad: bool) -> void:
	var a := _audio()
	if a != null:
		a.set_ad_mute(muted_for_ad)


func _detect_plugin() -> bool:
	if OS.get_name() != "Android" and OS.get_name() != "iOS":
		return false
	for c in ProjectSettings.get_global_class_list():
		_classes[String(c["class"])] = String(c["path"])
	return _classes.has("MobileAds") and _classes.has("AdRequest") and _classes.has("RewardedAdLoader")


func _cls(cls_name: String) -> Variant:
	if not _classes.has(cls_name):
		return null
	return load(String(_classes[cls_name]))


func _unit_id(kind: String) -> String:
	var table: Dictionary = TEST_IDS if use_test_ids() else PROD_IDS
	var os_name: String = OS.get_name()
	if not table.has(os_name):
		return ""
	return String(table[os_name].get(kind, ""))


func _script_has(cls: Variant, fn_name: String) -> bool:
	if not (cls is Script):
		return false
	for m in (cls as Script).get_script_method_list():
		if String(m.get("name", "")) == fn_name:
			return true
	return false


# ================================================================ Consent (UMP)
func _request_consent() -> void:
	var ump: Variant = _cls("UserMessagingPlatform")
	var params_cls: Variant = _cls("ConsentRequestParameters")
	if ump == null or params_cls == null:
		_init_sdk()
		return
	var params: Variant = params_cls.new()
	params.set("tag_for_under_age_of_consent", false)
	var info: Variant = ump.get("consent_information")
	if info == null:
		_init_sdk()
		return
	info.update(params, _on_consent_updated, _on_consent_failed)


func _on_consent_updated() -> void:
	privacy_options_changed.emit()
	var ump: Variant = _cls("UserMessagingPlatform")
	var info: Variant = ump.get("consent_information") if ump != null else null
	var form_available: bool = info != null and info.has_method("get_is_consent_form_available") \
		and info.get_is_consent_form_available()
	# Còn câu hỏi chưa trả lời (GDPR hoặc ATT trên iOS): hiện form trước, khởi tạo SDK sau khi đóng form,
	# để không có request quảng cáo nào chạy trước khi người chơi chọn cho phép / không cho phép theo dõi.
	if form_available and _consent_status_is("REQUIRED"):
		ump.load_consent_form(_on_form_loaded, _on_consent_failed)
		return
	_init_sdk_if_allowed()
	if form_available:
		# Nạp sẵn form để nút "Tùy chọn quảng cáo" mở nhanh.
		ump.load_consent_form(_on_form_loaded, _on_consent_failed)


func _on_form_loaded(form: Variant) -> void:
	_consent_form = form
	if _consent_status_is("REQUIRED"):
		form.show(_on_form_dismissed)
	else:
		_init_sdk_if_allowed()


func _on_form_dismissed(_err: Variant = null) -> void:
	privacy_options_changed.emit()
	_init_sdk_if_allowed()


func _on_consent_failed(_err: Variant = null) -> void:
	privacy_options_changed.emit()
	_init_sdk_if_allowed()


func _init_sdk_if_allowed() -> void:
	if can_request_ads():
		_init_sdk()


func can_request_ads() -> bool:
	if not _plugin_ok:
		return false
	var ump: Variant = _cls("UserMessagingPlatform")
	if ump == null:
		return true
	var info: Variant = ump.get("consent_information")
	if info == null:
		return true
	for fn in ["get_can_request_ads", "can_request_ads"]:
		if info.has_method(fn):
			return bool(info.call(fn))
	if _consent_status_known():
		return _consent_status_is("OBTAINED") or _consent_status_is("NOT_REQUIRED")
	return true


func _consent_status_known() -> bool:
	return _consent_status_is("OBTAINED") or _consent_status_is("NOT_REQUIRED") \
		or _consent_status_is("REQUIRED") or _consent_status_is("UNKNOWN")


func _consent_status_is(status_name: String) -> bool:
	var ump: Variant = _cls("UserMessagingPlatform")
	if ump == null:
		return false
	var info: Variant = ump.get("consent_information")
	if info == null or not info.has_method("get_consent_status"):
		return false
	var script: Script = info.get_script()
	if script == null:
		return false
	var consts: Dictionary = script.get_script_constant_map()
	if not consts.has("ConsentStatus"):
		return false
	var enum_map: Dictionary = consts["ConsentStatus"]
	return enum_map.has(status_name) and int(info.get_consent_status()) == int(enum_map[status_name])


func privacy_options_required() -> bool:
	if not _plugin_ok:
		return false
	var ump: Variant = _cls("UserMessagingPlatform")
	var info: Variant = ump.get("consent_information") if ump != null else null
	if info == null:
		return false
	if info.has_method("get_privacy_options_requirement_status"):
		var script: Script = info.get_script()
		var consts: Dictionary = script.get_script_constant_map() if script else {}
		var enum_map: Dictionary = consts.get("PrivacyOptionsRequirementStatus", {})
		if enum_map.has("REQUIRED"):
			return int(info.call("get_privacy_options_requirement_status")) == int(enum_map["REQUIRED"])
	if _consent_status_known():
		return not _consent_status_is("NOT_REQUIRED")
	return true


func show_privacy_options() -> void:
	if not _plugin_ok:
		status_message.emit(Localization.tr_key("ad_privacy_mobile_only"))
		return
	var ump: Variant = _cls("UserMessagingPlatform")
	if ump == null:
		return
	if _script_has(ump, "show_privacy_options_form"):
		ump.call("show_privacy_options_form", _on_privacy_dismissed)
		return
	ump.load_consent_form(_on_privacy_form_loaded, _on_privacy_form_failed)


func _on_privacy_form_loaded(form: Variant) -> void:
	_consent_form = form
	form.show(_on_privacy_dismissed)


func _on_privacy_form_failed(_e: Variant = null) -> void:
	status_message.emit(Localization.tr_key("ad_privacy_failed"))


func _on_privacy_dismissed(_e: Variant = null) -> void:
	privacy_options_changed.emit()


# ================================================================ Khởi tạo SDK
func _init_sdk() -> void:
	if _initialized:
		return
	_initialized = true
	var mobile_ads: Variant = _cls("MobileAds")
	if mobile_ads == null:
		return
	_apply_request_configuration(mobile_ads)
	var listener_cls: Variant = _cls("OnInitializationCompleteListener")
	if listener_cls == null:
		mobile_ads.initialize()
		_on_sdk_ready()
		return
	var listener: Variant = listener_cls.new()
	listener.set("on_initialization_complete", _on_sdk_ready)
	_init_listener = listener
	mobile_ads.initialize(listener)


func _on_sdk_ready(_status: Variant = null) -> void:
	if _sdk_ready:
		return
	_sdk_ready = true
	_load_rewarded()
	_load_interstitial()


func _apply_request_configuration(mobile_ads: Variant) -> void:
	var cfg_cls: Variant = _cls("RequestConfiguration")
	if cfg_cls == null or not _script_has(mobile_ads, "set_request_configuration"):
		return
	var cfg: Variant = cfg_cls.new()
	var consts: Dictionary = (cfg_cls as Script).get_script_constant_map() if cfg_cls is Script else {}
	var rating: Variant = consts.get("MAX_AD_CONTENT_RATING_" + MAX_AD_CONTENT_RATING)
	if rating != null:
		cfg.set("max_ad_content_rating", rating)
	mobile_ads.call("set_request_configuration", cfg)


# ================================================================ Rewarded
func _load_rewarded() -> void:
	if not _plugin_ok or not _sdk_ready or _loading_rewarded or _rewarded != null:
		return
	var loader_cls: Variant = _cls("RewardedAdLoader")
	var cb_cls: Variant = _cls("RewardedAdLoadCallback")
	var req_cls: Variant = _cls("AdRequest")
	if loader_cls == null or cb_cls == null or req_cls == null:
		return
	_loading_rewarded = true
	var cb: Variant = cb_cls.new()
	cb.set("on_ad_failed_to_load", _on_rewarded_failed)
	cb.set("on_ad_loaded", _on_rewarded_loaded)
	_rewarded_load_cb = cb
	var loader: Variant = loader_cls.new()
	_rewarded_loader = loader
	loader.load(_unit_id("rewarded"), req_cls.new(), cb)


func _on_rewarded_failed(_e: Variant = null) -> void:
	_loading_rewarded = false
	_rewarded_loader = null
	_rewarded_load_cb = null
	if is_inside_tree():
		get_tree().create_timer(30.0).timeout.connect(_load_rewarded)


func _on_rewarded_loaded(ad: Variant) -> void:
	_loading_rewarded = false
	_rewarded_loader = null
	_rewarded_load_cb = null
	_rewarded = ad
	_rewarded_fs_cb = _make_fullscreen_cb(true)
	ad.set("full_screen_content_callback", _rewarded_fs_cb)


func _on_user_earned(_item: Variant = null) -> void:
	_reward_earned = true


func show_rewarded(tag: String, callback: Callable = Callable()) -> void:
	_reward_tag = tag
	_reward_earned = false
	_reward_callback = callback
	if not _plugin_ok:
		if OS.is_debug_build() and not OS.has_feature("web") and DisplayServer.get_name() != "headless":
			_simulate_rewarded()
		elif DisplayServer.get_name() == "headless":
			_reward_earned = true
			_finish_reward(true)
		else:
			status_message.emit(Localization.tr_key("ad_not_ready"))
			_finish_reward(false)
		return
	if _rewarded == null:
		status_message.emit(Localization.tr_key("ad_loading"))
		_load_rewarded()
		_finish_reward(false)
		return
	var listener_cls: Variant = _cls("OnUserEarnedRewardListener")
	var listener: Variant = listener_cls.new() if listener_cls != null else null
	if listener != null:
		listener.set("on_user_earned_reward", _on_user_earned)
		_rewarded_earn_listener = listener
	_set_ad_audio_mute(true)
	_rewarded.show(listener)


func _finish_reward(earned: bool) -> void:
	_set_ad_audio_mute(false)
	var cb: Callable = _reward_callback
	_reward_callback = Callable()
	rewarded_finished.emit(_reward_tag, earned)
	if cb.is_valid():
		cb.call(earned)


func _simulate_rewarded() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 120
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.055, 0.05, 0.94)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	var lbl := Label.new()
	lbl.text = Localization.tr_key("ad_simulated")
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", Color("#fde68a"))
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.add_child(lbl)
	layer.add_child(bg)
	get_tree().root.add_child(layer)
	await get_tree().create_timer(1.2).timeout
	if is_instance_valid(layer):
		layer.queue_free()
	_reward_earned = true
	_finish_reward(true)


# ================================================================ Interstitial
func _load_interstitial() -> void:
	if not _plugin_ok or not _sdk_ready or _loading_interstitial or _interstitial != null:
		return
	var loader_cls: Variant = _cls("InterstitialAdLoader")
	var cb_cls: Variant = _cls("InterstitialAdLoadCallback")
	var req_cls: Variant = _cls("AdRequest")
	if loader_cls == null or cb_cls == null or req_cls == null:
		return
	_loading_interstitial = true
	var cb: Variant = cb_cls.new()
	cb.set("on_ad_failed_to_load", _on_interstitial_failed)
	cb.set("on_ad_loaded", _on_interstitial_loaded)
	_interstitial_load_cb = cb
	var loader: Variant = loader_cls.new()
	_interstitial_loader = loader
	loader.load(_unit_id("interstitial"), req_cls.new(), cb)


func _on_interstitial_failed(_e: Variant = null) -> void:
	_loading_interstitial = false
	_interstitial_loader = null
	_interstitial_load_cb = null
	if is_inside_tree():
		get_tree().create_timer(60.0).timeout.connect(_load_interstitial)


func _on_interstitial_loaded(ad: Variant) -> void:
	_loading_interstitial = false
	_interstitial_loader = null
	_interstitial_load_cb = null
	_interstitial = ad
	_interstitial_fs_cb = _make_fullscreen_cb(false)
	ad.set("full_screen_content_callback", _interstitial_fs_cb)


func maybe_show_interstitial(_placement: String = "") -> bool:
	if not _plugin_ok or _interstitial == null:
		return false
	var t: float = _t()
	if t - _session_start < INTERSTITIAL_SESSION_GRACE:
		return false
	if t - _last_interstitial < INTERSTITIAL_MIN_INTERVAL:
		return false
	if _interstitial_count >= INTERSTITIAL_MAX_PER_SESSION:
		return false
	_last_interstitial = t
	_interstitial_count += 1
	_set_ad_audio_mute(true)
	_interstitial.show()
	return true


func _make_fullscreen_cb(is_reward: bool) -> Variant:
	var cls: Variant = _cls("FullScreenContentCallback")
	if cls == null:
		return null
	var cb: Variant = cls.new()
	cb.set("on_ad_dismissed_full_screen_content", _on_fs_dismissed.bind(is_reward))
	cb.set("on_ad_failed_to_show_full_screen_content", _on_fs_failed.bind(is_reward))
	return cb


func _on_fs_dismissed(is_reward: bool) -> void:
	_on_fullscreen_closed(is_reward)


func _on_fs_failed(_e: Variant, is_reward: bool) -> void:
	_on_fullscreen_closed(is_reward)


func _on_fullscreen_closed(is_reward: bool) -> void:
	_set_ad_audio_mute(false)
	if is_reward:
		if _rewarded != null:
			_rewarded.destroy()
		_rewarded = null
		_rewarded_fs_cb = null
		_rewarded_earn_listener = null
		call_deferred("_finish_reward", _reward_earned)
		_load_rewarded()
	else:
		if _interstitial != null:
			_interstitial.destroy()
		_interstitial = null
		_interstitial_fs_cb = null
		_load_interstitial()
