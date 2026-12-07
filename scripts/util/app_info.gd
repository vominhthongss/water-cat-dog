class_name AppInfo
extends RefCounted

## Thông tin chung của app, đọc từ 1 chỗ duy nhất: project.godot (giống lofi-garden/scripts/util/app_info.gd).
##   - Tên game / phiên bản: mục [application] -> config/name, config/version
##   - Người làm, web, chính sách: mục [app_info]

const _DEFAULT_WEBSITE: String = "https://donutbitestudio.com"
const _DEFAULT_PRIVACY_PATH: String = "/water-cat-dog/policy.html"
const _DEFAULT_SUPPORT_PATH: String = "/water-cat-dog/"


static func game_name() -> String:
	return String(ProjectSettings.get_setting("application/config/name", "Water Cat Dog"))


static func short_name() -> String:
	return String(ProjectSettings.get_setting("app_info/short_name", "Water Cat Dog"))


static func version() -> String:
	return String(ProjectSettings.get_setting("application/config/version", "1.0.0"))


static func developer() -> String:
	return String(ProjectSettings.get_setting("app_info/developer", "donutbitestudio"))


static func website() -> String:
	return String(ProjectSettings.get_setting("app_info/website", _DEFAULT_WEBSITE)).trim_suffix("/")


static func support_email() -> String:
	return String(ProjectSettings.get_setting("app_info/support_email", "donutbitestudio@gmail.com"))


## Link chính sách = website + đường dẫn + ?lang=xx (ngôn ngữ đang chọn, vd: zh_CN).
static func privacy_url() -> String:
	return _page_url("app_info/privacy_policy_path", _DEFAULT_PRIVACY_PATH)


## Link trang hỗ trợ = website + đường dẫn + ?lang=xx.
static func support_url() -> String:
	return _page_url("app_info/support_path", _DEFAULT_SUPPORT_PATH)


static func _page_url(setting: String, default_path: String) -> String:
	var path: String = String(ProjectSettings.get_setting(setting, default_path))
	if not path.begins_with("/"):
		path = "/" + path
	return website() + path + "?lang=" + Localization.get_language().uri_encode()
