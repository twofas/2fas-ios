// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
internal enum T {
  /// Open source licenses
  internal static let aboutLicenses = T.tr("Localizable", "about_licenses", fallback: "Open source licenses")
  /// Dynamic Colors
  internal static let appearanceDynamicColors = T.tr("Localizable", "appearance_dynamic_colors", fallback: "Dynamic Colors")
  /// Dynamically change the app colors based on your wallpaper.
  internal static let appearanceDynamicColorsDescription = T.tr("Localizable", "appearance_dynamic_colors_description", fallback: "Dynamically change the app colors based on your wallpaper.")
  /// There was a problem with your Google Drive account permissions. Try to turn the sync on and off.
  internal static let backupErrorAuth = T.tr("Localizable", "backup_error_auth", fallback: "There was a problem with your Google Drive account permissions. Try to turn the sync on and off.")
  /// An error occurred during backup decryption. Please set your password again.
  internal static let backupErrorDecryptUnknown = T.tr("Localizable", "backup_error_decrypt_unknown", fallback: "An error occurred during backup decryption. Please set your password again.")
  /// An error occurred during backup encryption. Please set your password again.
  internal static let backupErrorEncryptUnknown = T.tr("Localizable", "backup_error_encrypt_unknown", fallback: "An error occurred during backup encryption. Please set your password again.")
  /// You need an active Internet connection to sync your backup. Please turn on your network connection and try again.
  internal static let backupErrorNetwork = T.tr("Localizable", "backup_error_network", fallback: "You need an active Internet connection to sync your backup. Please turn on your network connection and try again.")
  /// Your backup is password protected. Turn it on and enter your password.
  internal static let backupErrorNoPassword = T.tr("Localizable", "backup_error_no_password", fallback: "Your backup is password protected. Turn it on and enter your password.")
  /// An error occurred during backup sync. Please restart the app after a couple of minutes and try again.
  internal static let backupErrorUnknown = T.tr("Localizable", "backup_error_unknown", fallback: "An error occurred during backup sync. Please restart the app after a couple of minutes and try again.")
  /// Your backup is password protected but provided password is incorrect. Turn it on and enter your password.
  internal static let backupErrorWrongPassword = T.tr("Localizable", "backup_error_wrong_password", fallback: "Your backup is password protected but provided password is incorrect. Turn it on and enter your password.")
  /// Automatically store and sync your backup file in the hidden folder on your Google Drive. This folder is only accessible to the 2FAS app.
  internal static let backupExplanationMsg = T.tr("Localizable", "backup_explanation_msg", fallback: "Automatically store and sync your backup file in the hidden folder on your Google Drive. This folder is only accessible to the 2FAS app.")
  /// Turn On
  internal static let backupNoticeCta = T.tr("Localizable", "backup_notice_cta", fallback: "Turn On")
  /// Maybe Later
  internal static let backupNoticeLater = T.tr("Localizable", "backup_notice_later", fallback: "Maybe Later")
  /// Enable 2FAS Backup. In the event of a reset or loss of your phone, you will be able to restore all your Tokens.
  internal static let backupNoticeMsg = T.tr("Localizable", "backup_notice_msg", fallback: "Enable 2FAS Backup. In the event of a reset or loss of your phone, you will be able to restore all your Tokens.")
  /// 2FAS Backup
  internal static let backupNoticeTitle = T.tr("Localizable", "backup_notice_title", fallback: "2FAS Backup")
  /// Google account
  internal static let backupSettingsAccountTitle = T.tr("Localizable", "backup_settings_account_title", fallback: "Google account")
  /// If you delete this file from your Google Drive, synchronization on all synchronized devices will be disabled, and Tokens will remain only on this and other devices via local storage.
  internal static let backupSettingsDeleteSubtitle = T.tr("Localizable", "backup_settings_delete_subtitle", fallback: "If you delete this file from your Google Drive, synchronization on all synchronized devices will be disabled, and Tokens will remain only on this and other devices via local storage.")
  /// Delete backup file from Google Drive
  internal static let backupSettingsDeleteTitle = T.tr("Localizable", "backup_settings_delete_title", fallback: "Delete backup file from Google Drive")
  /// Remove the password for your Google Drive backup file.
  internal static let backupSettingsPasswordRemoveSubtitle = T.tr("Localizable", "backup_settings_password_remove_subtitle", fallback: "Remove the password for your Google Drive backup file.")
  /// Remove password
  internal static let backupSettingsPasswordRemoveTitle = T.tr("Localizable", "backup_settings_password_remove_title", fallback: "Remove password")
  /// Secure a Google Drive backup file with a custom password.
  internal static let backupSettingsPasswordSetSubtitle = T.tr("Localizable", "backup_settings_password_set_subtitle", fallback: "Secure a Google Drive backup file with a custom password.")
  /// Set password
  internal static let backupSettingsPasswordSetTitle = T.tr("Localizable", "backup_settings_password_set_title", fallback: "Set password")
  /// Last synchronization
  internal static let backupSettingsSyncTitle = T.tr("Localizable", "backup_settings_sync_title", fallback: "Last synchronization")
  /// Cancel
  internal static let backupTurnOffCancel = T.tr("Localizable", "backup_turn_off_cancel", fallback: "Cancel")
  /// Disable Sync
  internal static let backupTurnOffCta = T.tr("Localizable", "backup_turn_off_cta", fallback: "Disable Sync")
  /// 2FA Tokens will remain on this device and on your Google Drive, but will not be synced. You will also be logged out from your Google Account.
  internal static let backupTurnOffMsg1 = T.tr("Localizable", "backup_turn_off_msg1", fallback: "2FA Tokens will remain on this device and on your Google Drive, but will not be synced. You will also be logged out from your Google Account.")
  /// Remember, in case of loss or damage to this device or app removal, you may not be able to recover your Tokens, and you will lose access to online accounts secured by 2FA.
  internal static let backupTurnOffMsg2 = T.tr("Localizable", "backup_turn_off_msg2", fallback: "Remember, in case of loss or damage to this device or app removal, you may not be able to recover your Tokens, and you will lose access to online accounts secured by 2FA.")
  /// Turning Google Drive Sync off?
  internal static let backupTurnOffTitle = T.tr("Localizable", "backup_turn_off_title", fallback: "Turning Google Drive Sync off?")
  /// Use PIN this time
  internal static let biometricDialogAuthCancel = T.tr("Localizable", "biometric_dialog_auth_cancel", fallback: "Use PIN this time")
  /// Use your biometric credential
  internal static let biometricDialogAuthSubtitle = T.tr("Localizable", "biometric_dialog_auth_subtitle", fallback: "Use your biometric credential")
  /// Authenticate
  internal static let biometricDialogAuthTitle = T.tr("Localizable", "biometric_dialog_auth_title", fallback: "Authenticate")
  /// Cancel
  internal static let biometricDialogSetupCancel = T.tr("Localizable", "biometric_dialog_setup_cancel", fallback: "Cancel")
  /// Enable authentication
  internal static let biometricDialogSetupTitle = T.tr("Localizable", "biometric_dialog_setup_title", fallback: "Enable authentication")
  /// Sorry, brand not found
  internal static let brandEmptyMsg = T.tr("Localizable", "brand_empty_msg", fallback: "Sorry, brand not found")
  /// Browser name
  internal static let browserExtensionBrowserDialog = T.tr("Localizable", "browser_extension_browser_dialog", fallback: "Browser name")
  /// 2FAS will send you PUSH notifications whenever you log in to your online services using this web browser. You will no longer need to re-type your tokens for each use.
  internal static let browserExtensionResultSuccessDescription = T.tr("Localizable", "browser_extension_result_success_description", fallback: "2FAS will send you PUSH notifications whenever you log in to your online services using this web browser. You will no longer need to re-type your tokens for each use.")
  /// 2 F A S
  internal static let cfBundleSpokenName = T.tr("Localizable", "CFBundleSpokenName", fallback: "2 F A S")
  /// Advanced
  internal static let customizationAdvanced = T.tr("Localizable", "customization_advanced", fallback: "Advanced")
  /// Change branding
  internal static let customizationChangeBrand = T.tr("Localizable", "customization_change_brand", fallback: "Change branding")
  /// Edit label
  internal static let customizationEditLabel = T.tr("Localizable", "customization_edit_label", fallback: "Edit label")
  /// Personalization
  internal static let customizationPersonalization = T.tr("Localizable", "customization_personalization", fallback: "Personalization")
  /// Request an icon
  internal static let customizationRequestIcon = T.tr("Localizable", "customization_request_icon", fallback: "Request an icon")
  /// Service Assignment
  internal static let customizationServiceAssignment = T.tr("Localizable", "customization_service_assignment", fallback: "Service Assignment")
  /// Delete
  internal static let deleteServiceCta = T.tr("Localizable", "delete_service_cta", fallback: "Delete")
  /// from your 2FAS service list.
  /// 
  /// Remember, as long as you have second-factor authentication turned on, you will not log in to %s account without this token.
  internal static func deleteServiceMsg(_ p1: UnsafePointer<CChar>) -> String {
    return T.tr("Localizable", "delete_service_msg", p1, fallback: "from your 2FAS service list.\n\nRemember, as long as you have second-factor authentication turned on, you will not log in to %s account without this token.")
  }
  /// You are deleting
  internal static let deleteServiceTitle = T.tr("Localizable", "delete_service_title", fallback: "You are deleting")
  /// Export
  internal static let exportBackupCta = T.tr("Localizable", "export_backup_cta", fallback: "Export")
  /// Export this file to keep your 2FAS Tokens securely backed up. You can import it later to this or other devices using the 2FAS app.
  internal static let exportBackupMsg = T.tr("Localizable", "export_backup_msg", fallback: "Export this file to keep your 2FAS Tokens securely backed up. You can import it later to this or other devices using the 2FAS app.")
  /// Export file without password
  /// (not recommended)
  internal static let exportBackupPass = T.tr("Localizable", "export_backup_pass", fallback: "Export file without password\n(not recommended)")
  /// Share
  internal static let exportBackupShareCta = T.tr("Localizable", "export_backup_share_cta", fallback: "Share")
  /// Your backup file is ready for export
  internal static let exportBackupTitle = T.tr("Localizable", "export_backup_title", fallback: "Your backup file is ready for export")
  /// Aegis
  internal static let externalimportAegis = T.tr("Localizable", "externalimport_aegis", fallback: "Aegis")
  /// andOTP
  internal static let externalimportAndotp = T.tr("Localizable", "externalimport_andotp", fallback: "andOTP")
  /// Bitwarden
  internal static let externalimportBitwarden = T.tr("Localizable", "externalimport_bitwarden", fallback: "Bitwarden")
  /// Choose an app from the list and follow the instructions.
  internal static let externalimportDescription = T.tr("Localizable", "externalimport_description", fallback: "Choose an app from the list and follow the instructions.")
  /// Ente Auth
  internal static let externalimportEnte = T.tr("Localizable", "externalimport_ente", fallback: "Ente Auth")
  /// Google Authenticator
  internal static let externalimportGoogleAuthenticator = T.tr("Localizable", "externalimport_google_authenticator", fallback: "Google Authenticator")
  /// LastPass
  internal static let externalimportLastpass = T.tr("Localizable", "externalimport_lastpass", fallback: "LastPass")
  /// 1Password
  internal static let externalimportOnepassword = T.tr("Localizable", "externalimport_onepassword", fallback: "1Password")
  /// Proton Authenticator
  internal static let externalimportProton = T.tr("Localizable", "externalimport_proton", fallback: "Proton Authenticator")
  /// Raivo OTP
  internal static let externalimportRaivo = T.tr("Localizable", "externalimport_raivo", fallback: "Raivo OTP")
  /// Select app
  internal static let externalimportSelectApp = T.tr("Localizable", "externalimport_select_app", fallback: "Select app")
  /// In order to sync with Google, you need to enable an Internet connection.
  internal static let gdriveInternetMsg = T.tr("Localizable", "gdrive_internet_msg", fallback: "In order to sync with Google, you need to enable an Internet connection.")
  /// Internet Connection Required
  internal static let gdriveInternetTitle = T.tr("Localizable", "gdrive_internet_title", fallback: "Internet Connection Required")
  /// We need Google Drive permission in order to save the backup files in app data.
  internal static let gdrivePermissionMsg = T.tr("Localizable", "gdrive_permission_msg", fallback: "We need Google Drive permission in order to save the backup files in app data.")
  /// Google Drive Permission
  internal static let gdrivePermissionTitle = T.tr("Localizable", "gdrive_permission_title", fallback: "Google Drive Permission")
  /// In order to revoke access to Google Drive, you need to enable the Internet connection.
  internal static let gdriveWipeInternetMsg = T.tr("Localizable", "gdrive_wipe_internet_msg", fallback: "In order to revoke access to Google Drive, you need to enable the Internet connection.")
  /// Are you sure you want to delete this group?
  internal static let groupsDeleteMsg = T.tr("Localizable", "groups_delete_msg", fallback: "Are you sure you want to delete this group?")
  /// Import
  internal static let importBackupCta = T.tr("Localizable", "import_backup_cta", fallback: "Import")
  /// You are going to import a backup file with
  internal static let importBackupMsg1 = T.tr("Localizable", "import_backup_msg1", fallback: "You are going to import a backup file with")
  /// You are going to import an encrypted backup file.
  internal static let importBackupMsg1Encrypted = T.tr("Localizable", "import_backup_msg1_encrypted", fallback: "You are going to import an encrypted backup file.")
  /// The file will be synchronised with the app's service list.
  internal static let importBackupMsg2 = T.tr("Localizable", "import_backup_msg2", fallback: "The file will be synchronised with the app's service list.")
  /// Import backup from the file
  internal static let importBackupTitle = T.tr("Localizable", "import_backup_title", fallback: "Import backup from the file")
  /// Services successfully imported!
  internal static let importGaSuccess = T.tr("Localizable", "import_ga_success", fallback: "Services successfully imported!")
  /// System error! There is no system gallery app.
  internal static let intentErrorNoGalleryApp = T.tr("Localizable", "intent_error_no_gallery_app", fallback: "System error! There is no system gallery app.")
  /// No logs available
  internal static let logsEmpty = T.tr("Localizable", "logs_empty", fallback: "No logs available")
  /// Share logs
  internal static let logsShareTitle = T.tr("Localizable", "logs_share_title", fallback: "Share logs")
  /// Logs
  internal static let logsTitle = T.tr("Localizable", "logs_title", fallback: "Logs")
  /// Used for scanning QR codes
  internal static let nsCameraUsageDescription = T.tr("Localizable", "NSCameraUsageDescription", fallback: "Used for scanning QR codes")
  /// You can unlock the application using Face ID
  internal static let nsFaceIDUsageDescription = T.tr("Localizable", "NSFaceIDUsageDescription", fallback: "You can unlock the application using Face ID")
  /// A secure, local-first **Password Manager – 2FAS Pass**, designed to work alongside 2FAS Auth, keeping your Authenticator exactly as it is.
  internal static let passPromoBannerMsg = T.tr("Localizable", "pass_promo_banner_msg", fallback: "A secure, local-first **Password Manager – 2FAS Pass**, designed to work alongside 2FAS Auth, keeping your Authenticator exactly as it is.")
  /// Don't show again
  internal static let passPromoBannerNegativeCta = T.tr("Localizable", "pass_promo_banner_negative_cta", fallback: "Don't show again")
  /// Go to Store
  internal static let passPromoBannerPositiveCta = T.tr("Localizable", "pass_promo_banner_positive_cta", fallback: "Go to Store")
  /// We built something new for you!
  internal static let passPromoBannerTitle = T.tr("Localizable", "pass_promo_banner_title", fallback: "We built something new for you!")
  /// %d day ago
  internal static func pastDurationDays(_ p1: Int) -> String {
    return T.tr("Localizable", "past_duration_days", p1, fallback: "%d day ago")
  }
  /// %d days ago
  internal static func pastDurationDaysPlural(_ p1: Int) -> String {
    return T.tr("Localizable", "past_duration_days-plural", p1, fallback: "%d days ago")
  }
  /// 
  internal static let pastDurationDaysPlural2 = T.tr("Localizable", "past_duration_days-plural-2", fallback: "")
  /// 
  internal static let pastDurationDaysPlural3 = T.tr("Localizable", "past_duration_days-plural-3", fallback: "")
  /// 
  internal static let pastDurationDaysPlural4 = T.tr("Localizable", "past_duration_days-plural-4", fallback: "")
  /// 
  internal static let pastDurationDaysPlural5 = T.tr("Localizable", "past_duration_days-plural-5", fallback: "")
  /// %d hour ago
  internal static func pastDurationHours(_ p1: Int) -> String {
    return T.tr("Localizable", "past_duration_hours", p1, fallback: "%d hour ago")
  }
  /// %d hours ago
  internal static func pastDurationHoursPlural(_ p1: Int) -> String {
    return T.tr("Localizable", "past_duration_hours-plural", p1, fallback: "%d hours ago")
  }
  /// 
  internal static let pastDurationHoursPlural2 = T.tr("Localizable", "past_duration_hours-plural-2", fallback: "")
  /// 
  internal static let pastDurationHoursPlural3 = T.tr("Localizable", "past_duration_hours-plural-3", fallback: "")
  /// 
  internal static let pastDurationHoursPlural4 = T.tr("Localizable", "past_duration_hours-plural-4", fallback: "")
  /// 
  internal static let pastDurationHoursPlural5 = T.tr("Localizable", "past_duration_hours-plural-5", fallback: "")
  /// %d minute ago
  internal static func pastDurationMinutes(_ p1: Int) -> String {
    return T.tr("Localizable", "past_duration_minutes", p1, fallback: "%d minute ago")
  }
  /// %d minutes ago
  internal static func pastDurationMinutesPlural(_ p1: Int) -> String {
    return T.tr("Localizable", "past_duration_minutes-plural", p1, fallback: "%d minutes ago")
  }
  /// 
  internal static let pastDurationMinutesPlural2 = T.tr("Localizable", "past_duration_minutes-plural-2", fallback: "")
  /// 
  internal static let pastDurationMinutesPlural3 = T.tr("Localizable", "past_duration_minutes-plural-3", fallback: "")
  /// 
  internal static let pastDurationMinutesPlural4 = T.tr("Localizable", "past_duration_minutes-plural-4", fallback: "")
  /// 
  internal static let pastDurationMinutesPlural5 = T.tr("Localizable", "past_duration_minutes-plural-5", fallback: "")
  /// %d month ago
  internal static func pastDurationMonths(_ p1: Int) -> String {
    return T.tr("Localizable", "past_duration_months", p1, fallback: "%d month ago")
  }
  /// %d months ago
  internal static func pastDurationMonthsPlural(_ p1: Int) -> String {
    return T.tr("Localizable", "past_duration_months-plural", p1, fallback: "%d months ago")
  }
  /// 
  internal static let pastDurationMonthsPlural2 = T.tr("Localizable", "past_duration_months-plural-2", fallback: "")
  /// 
  internal static let pastDurationMonthsPlural3 = T.tr("Localizable", "past_duration_months-plural-3", fallback: "")
  /// 
  internal static let pastDurationMonthsPlural4 = T.tr("Localizable", "past_duration_months-plural-4", fallback: "")
  /// 
  internal static let pastDurationMonthsPlural5 = T.tr("Localizable", "past_duration_months-plural-5", fallback: "")
  /// a moment ago
  internal static let pastDurationSeconds = T.tr("Localizable", "past_duration_seconds", fallback: "a moment ago")
  /// moments ago
  internal static let pastDurationSecondsPlural = T.tr("Localizable", "past_duration_seconds-plural", fallback: "moments ago")
  /// 
  internal static let pastDurationSecondsPlural2 = T.tr("Localizable", "past_duration_seconds-plural-2", fallback: "")
  /// 
  internal static let pastDurationSecondsPlural3 = T.tr("Localizable", "past_duration_seconds-plural-3", fallback: "")
  /// %d week ago
  internal static func pastDurationWeeks(_ p1: Int) -> String {
    return T.tr("Localizable", "past_duration_weeks", p1, fallback: "%d week ago")
  }
  /// %d weeks ago
  internal static func pastDurationWeeksPlural(_ p1: Int) -> String {
    return T.tr("Localizable", "past_duration_weeks-plural", p1, fallback: "%d weeks ago")
  }
  /// 
  internal static let pastDurationWeeksPlural2 = T.tr("Localizable", "past_duration_weeks-plural-2", fallback: "")
  /// 
  internal static let pastDurationWeeksPlural3 = T.tr("Localizable", "past_duration_weeks-plural-3", fallback: "")
  /// 
  internal static let pastDurationWeeksPlural4 = T.tr("Localizable", "past_duration_weeks-plural-4", fallback: "")
  /// 
  internal static let pastDurationWeeksPlural5 = T.tr("Localizable", "past_duration_weeks-plural-5", fallback: "")
  /// Enable 2FAS Backup & Sync to ensure you never get locked out, even if you lose your phone - your peace of mind in one tap! 🔐📱
  internal static let periodicNotificationBackup = T.tr("Localizable", "periodic_notification_backup", fallback: "Enable 2FAS Backup & Sync to ensure you never get locked out, even if you lose your phone - your peace of mind in one tap! 🔐📱")
  /// Speed up your logins with the 2FAS Browser Extension! 🚀 Download now for a faster, more convenient authentication. 🌐✨
  internal static let periodicNotificationBrowserExtension = T.tr("Localizable", "periodic_notification_browser_extension", fallback: "Speed up your logins with the 2FAS Browser Extension! 🚀 Download now for a faster, more convenient authentication. 🌐✨")
  /// We're grateful for your support of 2FAS! 🌟 If you find our app helpful, consider making a donation to help us keep your digital world secure. Every bit helps! 🙏💙
  internal static let periodicNotificationDonate = T.tr("Localizable", "periodic_notification_donate", fallback: "We're grateful for your support of 2FAS! 🌟 If you find our app helpful, consider making a donation to help us keep your digital world secure. Every bit helps! 🙏💙")
  /// Glad you're with us at 2FAS! 🌟 Take a moment to discover helpful Tips & Tricks 🛠️ in the app for enhanced security 🔒.
  internal static let periodicNotificationTips = T.tr("Localizable", "periodic_notification_tips", fallback: "Glad you're with us at 2FAS! 🌟 Take a moment to discover helpful Tips & Tricks 🛠️ in the app for enhanced security 🔒.")
  /// Securely sync your data using Google Drive in case this device gets lost or damaged.
  internal static let quickSetupDriveSyncDescription = T.tr("Localizable", "quick_setup_drive_sync_description", fallback: "Securely sync your data using Google Drive in case this device gets lost or damaged.")
  /// Vault Sync
  internal static let quickSetupDriveSyncTitle = T.tr("Localizable", "quick_setup_drive_sync_title", fallback: "Vault Sync")
  /// PIN does not match! Please try again.
  internal static let securityErrorNoMatch = T.tr("Localizable", "security_error_no_match", fallback: "PIN does not match! Please try again.")
  /// Developer Options
  internal static let settingsDeveloperOptions = T.tr("Localizable", "settings_developer_options", fallback: "Developer Options")
  /// Manage Passwords
  internal static let settingsManagePasswordsTitle = T.tr("Localizable", "settings_manage_passwords_title", fallback: "Manage Passwords")
  /// Open 2FAS Pass
  internal static let settingsOpenTwofass = T.tr("Localizable", "settings_open_twofass", fallback: "Open 2FAS Pass")
  /// Install 2FAS Pass
  internal static let settingsOpenTwofassAppstore = T.tr("Localizable", "settings_open_twofass_appstore", fallback: "Install 2FAS Pass")
  /// s
  internal static let timeUnitSecondsShort = T.tr("Localizable", "time_unit_seconds_short", fallback: "s")
  /// Please update to the newest 2FAS version to get all features and maintain a high-security level.
  internal static let updateAppMsg = T.tr("Localizable", "update_app_msg", fallback: "Please update to the newest 2FAS version to get all features and maintain a high-security level.")
  /// Update app
  internal static let updateAppTitle = T.tr("Localizable", "update_app_title", fallback: "Update app")
  /// No services added
  internal static let widgetsEmptyMsg = T.tr("Localizable", "widgets_empty_msg", fallback: "No services added")
  /// Select which services will be visible on the widget:
  internal static let widgetsSelectMsg = T.tr("Localizable", "widgets_select_msg", fallback: "Select which services will be visible on the widget:")
  /// Yes, I am sure
  internal static let widgetsWarningCta = T.tr("Localizable", "widgets_warning_cta", fallback: "Yes, I am sure")
  /// Tokens visible in the widget are not protected by your PIN code.
  /// 
  /// Are you sure you want to display your Tokens in the widget?
  internal static let widgetsWarningMsg = T.tr("Localizable", "widgets_warning_msg", fallback: "Tokens visible in the widget are not protected by your PIN code.\n\nAre you sure you want to display your Tokens in the widget?")
  /// WARNING!
  internal static let widgetsWarningTitle = T.tr("Localizable", "widgets_warning_title", fallback: "WARNING!")
  internal enum About {
    /// Generate logs
    internal static let generateLogs = T.tr("Localizable", "about__generate_logs", fallback: "Generate logs")
    /// Generate
    internal static let generateLogsAlertAction = T.tr("Localizable", "about__generate_logs_alert_action", fallback: "Generate")
    /// Do you want to generate logs? It can take some time.
    internal static let generateLogsAlertMessage = T.tr("Localizable", "about__generate_logs_alert_message", fallback: "Do you want to generate logs? It can take some time.")
    /// Generate logs?
    internal static let generateLogsAlertTitle = T.tr("Localizable", "about__generate_logs_alert_title", fallback: "Generate logs?")
  }
  internal enum Android {
    /// 2FAS Auth
    internal static let appName = T.tr("Localizable", "android__app_name", fallback: "2FAS Auth")
  }
  internal enum App {
    /// 2FAS Authenticator
    internal static let name = T.tr("Localizable", "app__name", fallback: "2FAS Authenticator")
  }
  internal enum Appearance {
    /// Active search on startup.
    internal static let activeSearchDescription = T.tr("Localizable", "appearance__active_search_description", fallback: "Active search on startup.")
    /// Active search
    internal static let toggleActiveSearch = T.tr("Localizable", "appearance__toggle_active_search", fallback: "Active search")
  }
  internal enum AppleWatch {
    /// Install 2FAS Auth via Watch app
    internal static let installationFirstStep = T.tr("Localizable", "appleWatch__installation_first_step", fallback: "Install 2FAS Auth via Watch app")
    /// Open Watch app
    internal static let installationFirstStepLink = T.tr("Localizable", "appleWatch__installation_first_step_link", fallback: "Open Watch app")
    /// 2FAS Auth installation on Apple Watch
    internal static let installationInfoTitle = T.tr("Localizable", "appleWatch__installation_info_title", fallback: "2FAS Auth installation on Apple Watch")
    /// Ensure your iCloud Sync is enabled
    internal static let installationSecondStep = T.tr("Localizable", "appleWatch__installation_second_step", fallback: "Ensure your iCloud Sync is enabled")
    /// Go to 2FAS Backup settings
    internal static let installationSecondStepLink = T.tr("Localizable", "appleWatch__installation_second_step_link", fallback: "Go to 2FAS Backup settings")
  }
  internal enum Autofill {
    /// Add website
    internal static let addAddress = T.tr("Localizable", "autofill__add_address", fallback: "Add website")
    /// This website is already linked.
    internal static let addressDuplicate = T.tr("Localizable", "autofill__address_duplicate", fallback: "This website is already linked.")
    /// Enter a valid website address.
    internal static let addressInvalid = T.tr("Localizable", "autofill__address_invalid", fallback: "Enter a valid website address.")
    /// example.com
    internal static let addressPlaceholder = T.tr("Localizable", "autofill__address_placeholder", fallback: "example.com")
    /// Unlock to fill the code
    internal static let biometryReason = T.tr("Localizable", "autofill__biometry_reason", fallback: "Unlock to fill the code")
    /// Filling codes is blocked by your organization.
    internal static let blockedDescription = T.tr("Localizable", "autofill__blocked_description", fallback: "Filling codes is blocked by your organization.")
    /// Add a service in 2FAS to fill its codes here.
    internal static let emptyDescription = T.tr("Localizable", "autofill__empty_description", fallback: "Add a service in 2FAS to fill its codes here.")
    /// No services
    internal static let emptyTitle = T.tr("Localizable", "autofill__empty_title", fallback: "No services")
    /// Fill codes from 2FAS
    internal static let enable = T.tr("Localizable", "autofill__enable", fallback: "Fill codes from 2FAS")
    /// Lets you fill verification codes directly in Safari and apps. Turn it on or off in system Settings.
    internal static let enableFooter = T.tr("Localizable", "autofill__enable_footer", fallback: "Lets you fill verification codes directly in Safari and apps. Turn it on or off in system Settings.")
    /// Always use for %@
    internal static func linkPermanently(_ p1: Any) -> String {
      return T.tr("Localizable", "autofill__link_permanently", String(describing: p1), fallback: "Always use for %@")
    }
    /// Linked websites
    internal static let linkedAddresses = T.tr("Localizable", "autofill__linked_addresses", fallback: "Linked websites")
    /// Codes for this service are suggested on these websites.
    internal static let linkedAddressesFooter = T.tr("Localizable", "autofill__linked_addresses_footer", fallback: "Codes for this service are suggested on these websites.")
    /// Managed by your organization
    internal static let managedByOrganization = T.tr("Localizable", "autofill__managed_by_organization", fallback: "Managed by your organization")
    /// Remove this website?
    internal static let removeAddressTitle = T.tr("Localizable", "autofill__remove_address_title", fallback: "Remove this website?")
    /// Select service
    internal static let selectService = T.tr("Localizable", "autofill__select_service", fallback: "Select service")
    /// Fill linked services without PIN
    internal static let skipPin = T.tr("Localizable", "autofill__skip_pin", fallback: "Fill linked services without PIN")
    /// Codes for services linked to a website are filled from the keyboard suggestion without asking for your PIN or biometrics.
    internal static let skipPinFooter = T.tr("Localizable", "autofill__skip_pin_footer", fallback: "Codes for services linked to a website are filled from the keyboard suggestion without asking for your PIN or biometrics.")
    /// Off
    internal static let statusOff = T.tr("Localizable", "autofill__status_off", fallback: "Off")
    /// On
    internal static let statusOn = T.tr("Localizable", "autofill__status_on", fallback: "On")
    /// Suggested
    internal static let suggested = T.tr("Localizable", "autofill__suggested", fallback: "Suggested")
    /// AutoFill codes
    internal static let title = T.tr("Localizable", "autofill__title", fallback: "AutoFill codes")
    /// Open 2FAS to finish updating, then try again.
    internal static let unavailableDescription = T.tr("Localizable", "autofill__unavailable_description", fallback: "Open 2FAS to finish updating, then try again.")
    /// 2FAS needs to be opened
    internal static let unavailableTitle = T.tr("Localizable", "autofill__unavailable_title", fallback: "2FAS needs to be opened")
  }
  internal enum Backup {
    /// 2FAS Backup
    internal static let _2fasBackup = T.tr("Localizable", "backup__2fas_backup", fallback: "2FAS Backup")
    /// 2FAS Backup will be disabled to protect its integrity
    internal static let backupDisabledTitle = T.tr("Localizable", "backup__backup_disabled_title", fallback: "2FAS Backup will be disabled to protect its integrity")
    /// Set a password for this backup file
    internal static let backupFilePasswordTitle = T.tr("Localizable", "backup__backup_file_password_title", fallback: "Set a password for this backup file")
    /// Backup removal
    internal static let backupRemoval = T.tr("Localizable", "backup__backup_removal", fallback: "Backup removal")
    /// The encryption keys couldn't be created. Restart your device. If that doesn't help, make sure your device has free storage space and iCloud Keychain is turned on.
    internal static let cantCreateKeysMsg = T.tr("Localizable", "backup__cant_create_keys_msg", fallback: "The encryption keys couldn't be created. Restart your device. If that doesn't help, make sure your device has free storage space and iCloud Keychain is turned on.")
    /// Can't read this file. It can be damaged, or there was an error while trying to access it. Please choose another one
    internal static let cantReadFileError = T.tr("Localizable", "backup__cant_read_file_error", fallback: "Can't read this file. It can be damaged, or there was an error while trying to access it. Please choose another one")
    /// Change your password
    internal static let changePassword = T.tr("Localizable", "backup__change_password", fallback: "Change your password")
    /// Changing password
    internal static let changingPassword = T.tr("Localizable", "backup__changing_password", fallback: "Changing password")
    /// Check password
    internal static let checkPassword = T.tr("Localizable", "backup__check_password", fallback: "Check password")
    /// Checking...
    internal static let checking = T.tr("Localizable", "backup__checking", fallback: "Checking...")
    /// Choose another file
    internal static let chooseAntotherFile = T.tr("Localizable", "backup__choose_antother_file", fallback: "Choose another file")
    /// Cloud backup
    internal static let cloudBackup = T.tr("Localizable", "backup__cloud_backup", fallback: "Cloud backup")
    /// iCloud is encrypted with a System Key. Ensure that you have enabled the iCloud Keychain.
    internal static let cloudEncryptedSystem = T.tr("Localizable", "backup__cloud_encrypted_system", fallback: "iCloud is encrypted with a System Key. Ensure that you have enabled the iCloud Keychain.")
    /// iCloud is encrypted with a custom password. Enter the password and enable sync.
    internal static let cloudEncryptedUser = T.tr("Localizable", "backup__cloud_encrypted_user", fallback: "iCloud is encrypted with a custom password. Enter the password and enable sync.")
    /// Can't decrypt Cloud backup because it's encrypted using System Key, and you're using a custom password. Would you like to switch?
    internal static let cloudErrorMismatchKeyContent = T.tr("Localizable", "backup__cloud_error_mismatch_key_content", fallback: "Can't decrypt Cloud backup because it's encrypted using System Key, and you're using a custom password. Would you like to switch?")
    /// Cannot decrypt the iCloud Backup because no System Key was found. Make sure iCloud Keychain sync is enabled and working correctly. If you have a copy of the System Key that was used to create the Backup, you can import it manually in the Advanced section. You can also delete the Backup and start over.
    internal static let cloudErrorMissingSystemKeyContent = T.tr("Localizable", "backup__cloud_error_missing_system_key_content", fallback: "Cannot decrypt the iCloud Backup because no System Key was found. Make sure iCloud Keychain sync is enabled and working correctly. If you have a copy of the System Key that was used to create the Backup, you can import it manually in the Advanced section. You can also delete the Backup and start over.")
    /// Can't sync with Cloud backup because it was migrated to a newer version of the app. Update the app to continue using Cloud backup.
    internal static let cloudErrorNewVersionContent = T.tr("Localizable", "backup__cloud_error_new_version_content", fallback: "Can't sync with Cloud backup because it was migrated to a newer version of the app. Update the app to continue using Cloud backup.")
    /// Resolve
    internal static let cloudErrorResolveAction = T.tr("Localizable", "backup__cloud_error_resolve_action", fallback: "Resolve")
    /// Cloud backup error
    internal static let cloudErrorTitle = T.tr("Localizable", "backup__cloud_error_title", fallback: "Cloud backup error")
    /// Switch to System Key
    internal static let cloudSwitchSystemKey = T.tr("Localizable", "backup__cloud_switch_system_key", fallback: "Switch to System Key")
    /// Disable Cloud backup
    internal static let cloudTurnBackupOff = T.tr("Localizable", "backup__cloud_turn_backup_off", fallback: "Disable Cloud backup")
    /// Custom password
    internal static let customPassword = T.tr("Localizable", "backup__custom_password", fallback: "Custom password")
    /// Delete 2FAS Backup
    internal static let delete2fasBackup = T.tr("Localizable", "backup__delete_2fas_backup", fallback: "Delete 2FAS Backup")
    /// Google Sync will be disabled. Your Tokens will remain saved locally, but the 2FAS app will be logged out from your Google Account on this and your other synced devices.
    internal static let deleteFileMsg = T.tr("Localizable", "backup__delete_file_msg", fallback: "Google Sync will be disabled. Your Tokens will remain saved locally, but the 2FAS app will be logged out from your Google Account on this and your other synced devices.")
    /// Delete your backup file from Google Drive?
    internal static let deleteFileTitle = T.tr("Localizable", "backup__delete_file_title", fallback: "Delete your backup file from Google Drive?")
    /// I want to delete the Backup
    internal static let deleteTitle = T.tr("Localizable", "backup__delete_title", fallback: "I want to delete the Backup")
    /// Google Drive sync
    internal static let driveTitle = T.tr("Localizable", "backup__drive_title", fallback: "Google Drive sync")
    /// This file is encrypted. We support only unencrypted files
    internal static let encryptedFilesNotSupported = T.tr("Localizable", "backup__encrypted_files_not_supported", fallback: "This file is encrypted. We support only unencrypted files")
    /// Encryption:
    internal static let encryption = T.tr("Localizable", "backup__encryption", fallback: "Encryption:")
    /// Change password
    internal static let encryptionChangePassword = T.tr("Localizable", "backup__encryption_change_password", fallback: "Change password")
    /// Change encryption type
    internal static let encryptionChangeTitle = T.tr("Localizable", "backup__encryption_change_title", fallback: "Change encryption type")
    /// Enter password
    internal static let encryptionEnterPassword = T.tr("Localizable", "backup__encryption_enter_password", fallback: "Enter password")
    /// Select System or Custom password
    internal static let encryptionMethodFooter = T.tr("Localizable", "backup__encryption_method_footer", fallback: "Select System or Custom password")
    /// Custom password
    internal static let encryptionPassword = T.tr("Localizable", "backup__encryption_password", fallback: "Custom password")
    /// This password is used to encrypt your data. If you lose it, you won't be able to recover data from the iCloud backup.
    internal static let encryptionPasswordDescription = T.tr("Localizable", "backup__encryption_password_description", fallback: "This password is used to encrypt your data. If you lose it, you won't be able to recover data from the iCloud backup.")
    /// Select encryption type
    internal static let encryptionSelect = T.tr("Localizable", "backup__encryption_select", fallback: "Select encryption type")
    /// System Key
    internal static let encryptionSystemKey = T.tr("Localizable", "backup__encryption_system_key", fallback: "System Key")
    /// Encryption
    internal static let encryptionTitle = T.tr("Localizable", "backup__encryption_title", fallback: "Encryption")
    /// Encryption type
    internal static let encryptionType = T.tr("Localizable", "backup__encryption_type", fallback: "Encryption type")
    /// Enter Cloud backup password
    internal static let enterCloudBackupPasswordTitle = T.tr("Localizable", "backup__enter_cloud_backup_password_title", fallback: "Enter Cloud backup password")
    /// iCloud backup is encrypted with your password. Enter it to enable sync.
    internal static let enterPasswordDescription = T.tr("Localizable", "backup__enter_password_description", fallback: "iCloud backup is encrypted with your password. Enter it to enable sync.")
    /// Type in password
    internal static let enterPasswordDialogTitle = T.tr("Localizable", "backup__enter_password_dialog_title", fallback: "Type in password")
    /// Failure! %@
    internal static func enterPasswordFailure(_ p1: Any) -> String {
      return T.tr("Localizable", "backup__enter_password_failure", String(describing: p1), fallback: "Failure! %@")
    }
    /// It looks like your Google Drive backup file is password-protected. Type in the correct password to proceed. If you’d like to wipe your Google Drive backup file,
    internal static let enterPasswordGoogleDriveMsg1 = T.tr("Localizable", "backup__enter_password_google_drive_msg1", fallback: "It looks like your Google Drive backup file is password-protected. Type in the correct password to proceed. If you’d like to wipe your Google Drive backup file,")
    /// tap here to see how
    internal static let enterPasswordGoogleDriveMsg2 = T.tr("Localizable", "backup__enter_password_google_drive_msg2", fallback: "tap here to see how")
    /// Type in a password for this backup file to proceed with the import process
    internal static let enterPasswordTitle = T.tr("Localizable", "backup__enter_password_title", fallback: "Type in a password for this backup file to proceed with the import process")
    /// Wrong password! Please try again. Also, check if iCloud Keychain is enabled, or import the required keys manually from the device that created this backup.
    internal static let enterPasswordWrongPassword = T.tr("Localizable", "backup__enter_password_wrong_password", fallback: "Wrong password! Please try again. Also, check if iCloud Keychain is enabled, or import the required keys manually from the device that created this backup.")
    /// The encryption keys couldn't be created
    internal static let errorCantCreateKeys = T.tr("Localizable", "backup__error_cant_create_keys", fallback: "The encryption keys couldn't be created")
    /// iCloud backup encryption keys are missing
    internal static let errorMissingAllKeys = T.tr("Localizable", "backup__error_missing_all_keys", fallback: "iCloud backup encryption keys are missing")
    /// iCloud backup System Key is missing
    internal static let errorMissingSystemKey = T.tr("Localizable", "backup__error_missing_system_key", fallback: "iCloud backup System Key is missing")
    /// The backup password is needed on this device
    internal static let errorMissingUserKey = T.tr("Localizable", "backup__error_missing_user_key", fallback: "The backup password is needed on this device")
    /// Some data in the iCloud backup can't be read
    internal static let errorUnreadableRecords = T.tr("Localizable", "backup__error_unreadable_records", fallback: "Some data in the iCloud backup can't be read")
    /// Error while exporting the file
    internal static let errorWhileExportingFile = T.tr("Localizable", "backup__error_while_exporting_file", fallback: "Error while exporting the file")
    /// Export
    internal static let export = T.tr("Localizable", "backup__export", fallback: "Export")
    /// File successfully saved!
    internal static let exportResultSuccess = T.tr("Localizable", "backup__export_result_success", fallback: "File successfully saved!")
    /// Export backup to file
    internal static let exportToBackupFile = T.tr("Localizable", "backup__export_to_backup_file", fallback: "Export backup to file")
    /// Export to file
    internal static let exportToFile = T.tr("Localizable", "backup__export_to_file", fallback: "Export to file")
    /// File Backup
    internal static let fileBackup = T.tr("Localizable", "backup__file_backup", fallback: "File Backup")
    /// Use File Backup for offline backup of your tokens.
    internal static let fileBackupOfflineTitle = T.tr("Localizable", "backup__file_backup_offline_title", fallback: "Use File Backup for offline backup of your tokens.")
    /// File error!
    internal static let fileError = T.tr("Localizable", "backup__file_error", fallback: "File error!")
    /// Google Drive has been disabled by the user
    internal static let googleDriveDisabledTitle = T.tr("Localizable", "backup__google_drive_disabled_title", fallback: "Google Drive has been disabled by the user")
    /// Google Drive is not available
    internal static let googleDriveNotAvailable = T.tr("Localizable", "backup__google_drive_not_available", fallback: "Google Drive is not available")
    /// There's a problem with Google Drive. Check system settings
    internal static let googleDriveProblemTitle = T.tr("Localizable", "backup__google_drive_problem_title", fallback: "There's a problem with Google Drive. Check system settings")
    /// iCloud has been disabled by the user
    internal static let icloudDisabledTitle = T.tr("Localizable", "backup__icloud_disabled_title", fallback: "iCloud has been disabled by the user")
    /// iCloud is not available
    internal static let icloudNotAvailable = T.tr("Localizable", "backup__icloud_not_available", fallback: "iCloud is not available")
    /// There's a problem with iCloud. Check system settings
    internal static let icloudProblem = T.tr("Localizable", "backup__icloud_problem", fallback: "There's a problem with iCloud. Check system settings")
    /// iCloud Sync
    internal static let icloudSync = T.tr("Localizable", "backup__icloud_sync", fallback: "iCloud Sync")
    /// iCloud Sync Status
    internal static let icloudSyncStatus = T.tr("Localizable", "backup__icloud_sync_status", fallback: "iCloud Sync Status")
    /// Import
    internal static let `import` = T.tr("Localizable", "backup__import", fallback: "Import")
    /// Import backup file
    internal static let importBackupFile = T.tr("Localizable", "backup__import_backup_file", fallback: "Import backup file")
    /// Import completed successfully
    internal static let importCompletedSuccessfuly = T.tr("Localizable", "backup__import_completed_successfuly", fallback: "Import completed successfully")
    /// The file you are trying to import is invalid or damaged. Please choose another file.
    internal static let importErrorFileInvalid = T.tr("Localizable", "backup__import_error_file_invalid", fallback: "The file you are trying to import is invalid or damaged. Please choose another file.")
    /// The file you are trying to import is too big. Size limit is 10 MB.
    internal static let importErrorFileSize = T.tr("Localizable", "backup__import_error_file_size", fallback: "The file you are trying to import is too big. Size limit is 10 MB.")
    /// Import file
    internal static let importFile = T.tr("Localizable", "backup__import_file", fallback: "Import file")
    /// You can import exported files on other devices with the 2FAS application
    internal static let importFileTitle = T.tr("Localizable", "backup__import_file_title", fallback: "You can import exported files on other devices with the 2FAS application")
    /// The backup file you're attempting to import is not supported in this application version. The application only supports backup format versions up to %d, while the file you're importing is version %d.
    internal static func importInvalidVersion(_ p1: Int, _ p2: Int) -> String {
      return T.tr("Localizable", "backup__import_invalid_version", p1, p2, fallback: "The backup file you're attempting to import is not supported in this application version. The application only supports backup format versions up to %d, while the file you're importing is version %d.")
    }
    /// You're going to import a backup file containing
    internal static let importOtherDevices = T.tr("Localizable", "backup__import_other_devices", fallback: "You're going to import a backup file containing")
    /// Incorrect character. Use only letters A-Z, a-z, digits and special characters: -_/!#$%&+*~@?=^.,'(){}[]:;<>|
    internal static let incorrectCharacterError = T.tr("Localizable", "backup__incorrect_character_error", fallback: "Incorrect character. Use only letters A-Z, a-z, digits and special characters: -_/!#$%&+*~@?=^.,'(){}[]:;<>|")
    /// Incorrect Password
    internal static let incorrectPassword = T.tr("Localizable", "backup__incorrect_password", fallback: "Incorrect Password")
    /// Couldn't back up Tokens because "%@" secret contains invalid characters. Remove it from the list and try again
    internal static func incorrectSecret(_ p1: Any) -> String {
      return T.tr("Localizable", "backup__incorrect_secret", String(describing: p1), fallback: "Couldn't back up Tokens because \"%@\" secret contains invalid characters. Remove it from the list and try again")
    }
    /// System Key
    internal static let keyImportSystemKey = T.tr("Localizable", "backup__key_import_system_key", fallback: "System Key")
    /// Failed to import keys.
    internal static let keysImportError = T.tr("Localizable", "backup__keys_import_error", fallback: "Failed to import keys.")
    /// These keys can't be checked
    internal static let keysImportUnverifiedTitle = T.tr("Localizable", "backup__keys_import_unverified_title", fallback: "These keys can't be checked")
    /// Your iCloud backup is protected with a password, so the keys in the file can't be checked against it. They will replace the encryption keys on all your devices. If they aren't the keys of this backup, your other devices will ask for the backup password again and paired Apple Watches will have to be paired again. Import only a file exported from this backup.
    internal static let keysImportUnverifiedWarning = T.tr("Localizable", "backup__keys_import_unverified_warning", fallback: "Your iCloud backup is protected with a password, so the keys in the file can't be checked against it. They will replace the encryption keys on all your devices. If they aren't the keys of this backup, your other devices will ask for the backup password again and paired Apple Watches will have to be paired again. Import only a file exported from this backup.")
    /// Importing keys will overwrite your current encryption keys. Do you want to continue?
    internal static let keysImportWarning = T.tr("Localizable", "backup__keys_import_warning", fallback: "Importing keys will overwrite your current encryption keys. Do you want to continue?")
    /// These keys can't decrypt your iCloud backup – it was encrypted with different keys or with a password. Nothing was changed.
    internal static let keysImportWrongKeys = T.tr("Localizable", "backup__keys_import_wrong_keys", fallback: "These keys can't decrypt your iCloud backup – it was encrypted with different keys or with a password. Nothing was changed.")
    /// Local file
    internal static let localFileTitle = T.tr("Localizable", "backup__local_file_title", fallback: "Local file")
    /// List is empty. Pair Watch using + button
    internal static let managePairedWatchesEmptyList = T.tr("Localizable", "backup__manage_paired_watches_empty_list", fallback: "List is empty. Pair Watch using + button")
    /// Add, remove or rename synced Apple Watches.
    internal static let managePairedWatchesFooter = T.tr("Localizable", "backup__manage_paired_watches_footer", fallback: "Add, remove or rename synced Apple Watches.")
    /// Rename
    internal static let managePairedWatchesRenameAction = T.tr("Localizable", "backup__manage_paired_watches_rename_action", fallback: "Rename")
    /// Enter new device name
    internal static let managePairedWatchesRenameDescription = T.tr("Localizable", "backup__manage_paired_watches_rename_description", fallback: "Enter new device name")
    /// Rename Watch
    internal static let managePairedWatchesRenameTitle = T.tr("Localizable", "backup__manage_paired_watches_rename_title", fallback: "Rename Watch")
    /// Cloud backup is syncing...
    internal static let managePairedWatchesSyncing = T.tr("Localizable", "backup__manage_paired_watches_syncing", fallback: "Cloud backup is syncing...")
    /// Manage paired Apple Watches
    internal static let managePairedWatchesTitle = T.tr("Localizable", "backup__manage_paired_watches_title", fallback: "Manage paired Apple Watches")
    /// Apple Watches
    internal static let managePairedWatchesTitleShort = T.tr("Localizable", "backup__manage_paired_watches_title_short", fallback: "Apple Watches")
    /// Manage Backup
    internal static let manageTitle = T.tr("Localizable", "backup__manage_title", fallback: "Manage Backup")
    /// We're upgrading the app to bring you new awesome security features.
    internal static let migrationDescription = T.tr("Localizable", "backup__migration_description", fallback: "We're upgrading the app to bring you new awesome security features.")
    /// Please wait...
    internal static let migrationSubtitle = T.tr("Localizable", "backup__migration_subtitle", fallback: "Please wait...")
    /// Upgrade in progress
    internal static let migrationTitle = T.tr("Localizable", "backup__migration_title", fallback: "Upgrade in progress")
    /// Clear backup
    internal static let missingKeyClearAction = T.tr("Localizable", "backup__missing_key_clear_action", fallback: "Clear backup")
    /// Everything in your iCloud backup will be deleted and replaced with the data on this device. This can't be undone.
    internal static let missingKeyClearConfirmMsg = T.tr("Localizable", "backup__missing_key_clear_confirm_msg", fallback: "Everything in your iCloud backup will be deleted and replaced with the data on this device. This can't be undone.")
    /// Clear the iCloud backup?
    internal static let missingKeyClearConfirmTitle = T.tr("Localizable", "backup__missing_key_clear_confirm_title", fallback: "Clear the iCloud backup?")
    /// The iCloud backup couldn't be cleared. Check your internet connection and try again. Nothing was changed.
    internal static let missingKeyClearFailed = T.tr("Localizable", "backup__missing_key_clear_failed", fallback: "The iCloud backup couldn't be cleared. Check your internet connection and try again. Nothing was changed.")
    /// Clear the iCloud backup and start over using the data on this device.
    internal static let missingKeyClearMsg = T.tr("Localizable", "backup__missing_key_clear_msg", fallback: "Clear the iCloud backup and start over using the data on this device.")
    /// I don't have the keys
    internal static let missingKeyClearTitle = T.tr("Localizable", "backup__missing_key_clear_title", fallback: "I don't have the keys")
    /// Create new key
    internal static let missingKeyCreateAction = T.tr("Localizable", "backup__missing_key_create_action", fallback: "Create new key")
    /// If another device still has the current System Key, the key will be replaced there too, and that device will ask for the backup password again. Keys previously exported to a file will stop working.
    internal static let missingKeyCreateConfirmMsg = T.tr("Localizable", "backup__missing_key_create_confirm_msg", fallback: "If another device still has the current System Key, the key will be replaced there too, and that device will ask for the backup password again. Keys previously exported to a file will stop working.")
    /// Create a new System Key?
    internal static let missingKeyCreateConfirmTitle = T.tr("Localizable", "backup__missing_key_create_confirm_title", fallback: "Create a new System Key?")
    /// Use this only if none of your other devices has the System Key. They will ask for the backup password again.
    internal static let missingKeyCreateMsg = T.tr("Localizable", "backup__missing_key_create_msg", fallback: "Use this only if none of your other devices has the System Key. They will ask for the backup password again.")
    /// Create a new System Key
    internal static let missingKeyCreateTitle = T.tr("Localizable", "backup__missing_key_create_title", fallback: "Create a new System Key")
    /// If you exported your encryption keys to a file, import that file to restore access.
    internal static let missingKeyImportMsg = T.tr("Localizable", "backup__missing_key_import_msg", fallback: "If you exported your encryption keys to a file, import that file to restore access.")
    /// Import the missing keys
    internal static let missingKeyImportTitle = T.tr("Localizable", "backup__missing_key_import_title", fallback: "Import the missing keys")
    /// Open the Settings app, tap your name, then iCloud, and make sure Passwords & Keychain is turned on. The missing keys may then sync back automatically.
    internal static let missingKeyKeychainMsg = T.tr("Localizable", "backup__missing_key_keychain_msg", fallback: "Open the Settings app, tap your name, then iCloud, and make sure Passwords & Keychain is turned on. The missing keys may then sync back automatically.")
    /// Make sure iCloud Keychain is on
    internal static let missingKeyKeychainTitle = T.tr("Localizable", "backup__missing_key_keychain_title", fallback: "Make sure iCloud Keychain is on")
    /// Your iCloud backup is protected with your password. Without the System Key, this device can't export the encryption keys or pair with an Apple Watch.
    internal static let missingKeyLocalSystemMsg = T.tr("Localizable", "backup__missing_key_local_system_msg", fallback: "Your iCloud backup is protected with your password. Without the System Key, this device can't export the encryption keys or pair with an Apple Watch.")
    /// Enter password
    internal static let missingKeyPasswordAction = T.tr("Localizable", "backup__missing_key_password_action", fallback: "Enter password")
    /// Your iCloud backup is protected with a password. Enter it to access the backup on this device.
    internal static let missingKeyPasswordMsg = T.tr("Localizable", "backup__missing_key_password_msg", fallback: "Your iCloud backup is protected with a password. Enter it to access the backup on this device.")
    /// Enter your backup password
    internal static let missingKeyPasswordTitle = T.tr("Localizable", "backup__missing_key_password_title", fallback: "Enter your backup password")
    /// This password doesn't match your iCloud backup. Try again.
    internal static let missingKeyPasswordWrong = T.tr("Localizable", "backup__missing_key_password_wrong", fallback: "This password doesn't match your iCloud backup. Try again.")
    /// Your iCloud backup encryption keys are missing
    internal static let missingKeyTitleAll = T.tr("Localizable", "backup__missing_key_title_all", fallback: "Your iCloud backup encryption keys are missing")
    /// The iCloud backup System Key is missing on this device
    internal static let missingKeyTitleLocalSystem = T.tr("Localizable", "backup__missing_key_title_local_system", fallback: "The iCloud backup System Key is missing on this device")
    /// Your iCloud backup System Key is missing
    internal static let missingKeyTitleSystem = T.tr("Localizable", "backup__missing_key_title_system", fallback: "Your iCloud backup System Key is missing")
    /// Your backup password is needed
    internal static let missingKeyTitleUser = T.tr("Localizable", "backup__missing_key_title_user", fallback: "Your backup password is needed")
    /// Missing System Key
    internal static let missingSystemKey = T.tr("Localizable", "backup__missing_system_key", fallback: "Missing System Key")
    /// The last iCloud sync has moved all your services to the Trash. You can restore them at any time.
    internal static let movedToTrashMessage = T.tr("Localizable", "backup__moved_to_trash_message", fallback: "The last iCloud sync has moved all your services to the Trash. You can restore them at any time.")
    /// iCloud Sync result
    internal static let movedToTrashTitle = T.tr("Localizable", "backup__moved_to_trash_title", fallback: "iCloud Sync result")
    /// %d new services
    internal static func newServices(_ p1: Int) -> String {
      return T.tr("Localizable", "backup__new_services", p1, fallback: "%d new services")
    }
    /// Nothing to import
    internal static let noNewServices = T.tr("Localizable", "backup__no_new_services", fallback: "Nothing to import")
    /// Either this file is empty, or all the services within are already available in the app
    internal static let noNewServicesError = T.tr("Localizable", "backup__no_new_services_error", fallback: "Either this file is empty, or all the services within are already available in the app")
    /// Password
    internal static let password = T.tr("Localizable", "backup__password", fallback: "Password")
    /// Password may only contain letters, numbers, spaces and symbols.
    internal static let passwordCharactersError = T.tr("Localizable", "backup__password_characters_error", fallback: "Password may only contain letters, numbers, spaces and symbols.")
    /// Password must be %d-%d characters long.
    internal static func passwordLengthError(_ p1: Int, _ p2: Int) -> String {
      return T.tr("Localizable", "backup__password_length_error", p1, p2, fallback: "Password must be %d-%d characters long.")
    }
    /// Passwords do not match.
    internal static let passwordMatchError = T.tr("Localizable", "backup__password_match_error", fallback: "Passwords do not match.")
    /// Only letters, digits, spaces and special characters (!@#$%^&*()-_) are allowed.
    internal static let passwordRulesDescription = T.tr("Localizable", "backup__password_rules_description", fallback: "Only letters, digits, spaces and special characters (!@#$%^&*()-_) are allowed.")
    /// Password set successfully
    internal static let passwordSet = T.tr("Localizable", "backup__password_set", fallback: "Password set successfully")
    /// Enter your password to additionally protect the contents of your backup. If you forget this password, you will need to remove the backup and start over.
    internal static let passwordSetDescription = T.tr("Localizable", "backup__password_set_description", fallback: "Enter your password to additionally protect the contents of your backup. If you forget this password, you will need to remove the backup and start over.")
    /// Passwords don't match
    internal static let passwordsDontMatch = T.tr("Localizable", "backup__passwords_dont_match", fallback: "Passwords don't match")
    /// Go to backup settings
    internal static let reminderCta = T.tr("Localizable", "backup__reminder_cta", fallback: "Go to backup settings")
    /// Google Drive not synced.
    internal static let reminderMsg = T.tr("Localizable", "backup__reminder_msg", fallback: "Google Drive not synced.")
    /// Enter the backup password to proceed with removal.
    internal static let removePasswordMsg = T.tr("Localizable", "backup__remove_password_msg", fallback: "Enter the backup password to proceed with removal.")
    /// Removing password
    internal static let removingPassword = T.tr("Localizable", "backup__removing_password", fallback: "Removing password")
    /// Repeat password
    internal static let repeatPassword = T.tr("Localizable", "backup__repeat_password", fallback: "Repeat password")
    /// Enter the backup password to proceed with revoking access to Google.
    internal static let revokeGoogleAccessMsg = T.tr("Localizable", "backup__revoke_google_access_msg", fallback: "Enter the backup password to proceed with revoking access to Google.")
    /// Save and export
    internal static let saveAndExport = T.tr("Localizable", "backup__save_and_export", fallback: "Save and export")
    /// Save file
    internal static let saveFile = T.tr("Localizable", "backup__save_file", fallback: "Save file")
    /// RECOMMENDED: iCloud Sync keeps your Tokens secure in Apple iCloud in case of loss or damage to your device. Keep it turned on.
    internal static let sectionDescription = T.tr("Localizable", "backup__section_description", fallback: "RECOMMENDED: iCloud Sync keeps your Tokens secure in Apple iCloud in case of loss or damage to your device. Keep it turned on.")
    /// RECOMMENDED: Google Drive Sync keeps your Tokens secure in Google Drive in case of loss or damage to your device. Keep it turned on.
    internal static let sectionDescriptionGoogle = T.tr("Localizable", "backup__section_description_google", fallback: "RECOMMENDED: Google Drive Sync keeps your Tokens secure in Google Drive in case of loss or damage to your device. Keep it turned on.")
    /// NOTE: iCloud Sync stores encryption keys in iCloud Keychain. If iCloud Keychain is disabled, please export your keys manually from the Advanced section. Without doing so, restoring your data or syncing to other devices will not be possible.
    internal static let sectionNote = T.tr("Localizable", "backup__section_note", fallback: "NOTE: iCloud Sync stores encryption keys in iCloud Keychain. If iCloud Keychain is disabled, please export your keys manually from the Advanced section. Without doing so, restoring your data or syncing to other devices will not be possible.")
    /// %d Services imported.
    internal static func servicesImportedCount(_ p1: Int) -> String {
      return T.tr("Localizable", "backup__services_imported_count", p1, fallback: "%d Services imported.")
    }
    /// Services from the file will be merged with the ones in your app
    internal static let servicesMergeTitle = T.tr("Localizable", "backup__services_merge_title", fallback: "Services from the file will be merged with the ones in your app")
    /// Set your password
    internal static let setPassword = T.tr("Localizable", "backup__set_password", fallback: "Set your password")
    /// To increase the protection of your backup file, please set the password
    internal static let setPasswordTitle = T.tr("Localizable", "backup__set_password_title", fallback: "To increase the protection of your backup file, please set the password")
    /// Setting password
    internal static let settingPassword = T.tr("Localizable", "backup__setting_password", fallback: "Setting password")
    /// Could not share file!
    internal static let shareResultFailure = T.tr("Localizable", "backup__share_result_failure", fallback: "Could not share file!")
    /// State:
    internal static let state = T.tr("Localizable", "backup__state", fallback: "State:")
    /// Sync is disabled.
    internal static let syncDisabled = T.tr("Localizable", "backup__sync_disabled", fallback: "Sync is disabled.")
    /// Sync not available: %@
    internal static func syncNotAvailable(_ p1: Any) -> String {
      return T.tr("Localizable", "backup__sync_not_available", String(describing: p1), fallback: "Sync not available: %@")
    }
    /// Syncing…
    internal static let syncStatusProgress = T.tr("Localizable", "backup__sync_status_progress", fallback: "Syncing…")
    /// Waiting for sync…
    internal static let syncStatusWaiting = T.tr("Localizable", "backup__sync_status_waiting", fallback: "Waiting for sync…")
    /// Synced
    internal static let synced = T.tr("Localizable", "backup__synced", fallback: "Synced")
    /// Synchronization settings
    internal static let synchronizationSettings = T.tr("Localizable", "backup__synchronization_settings", fallback: "Synchronization settings")
    /// System Key
    internal static let systemKey = T.tr("Localizable", "backup__system_key", fallback: "System Key")
    /// Provided phrase is too short (min. 3 chars)
    internal static let toShortError = T.tr("Localizable", "backup__to_short_error", fallback: "Provided phrase is too short (min. 3 chars)")
    /// Some data in your iCloud backup can't be read on this device, so the backup has been turned off. Nothing was changed. If you're changing the backup password on another device, wait until that's finished, then turn the backup on again. If this keeps happening, clear the iCloud backup and start over using the data on this device.
    internal static let unreadableRecordsMsg = T.tr("Localizable", "backup__unreadable_records_msg", fallback: "Some data in your iCloud backup can't be read on this device, so the backup has been turned off. Nothing was changed. If you're changing the backup password on another device, wait until that's finished, then turn the backup on again. If this keeps happening, clear the iCloud backup and start over using the data on this device.")
    /// You'll need a new version of the app to import the contents of this file. You can find the newest version in the App Store
    internal static let updateRequiredToImportTitle = T.tr("Localizable", "backup__update_required_to_import_title", fallback: "You'll need a new version of the app to import the contents of this file. You can find the newest version in the App Store")
    /// You'll need a new version of the app to import the contents of this file. You can find the newest version in the Google Store
    internal static let updateRequiredToImportTitle2 = T.tr("Localizable", "backup__update_required_to_import_title_2", fallback: "You'll need a new version of the app to import the contents of this file. You can find the newest version in the Google Store")
    /// User is over quota on iCloud
    internal static let userOverQuotaIcloud = T.tr("Localizable", "backup__user_over_quota_icloud", fallback: "User is over quota on iCloud")
    /// iCloud backup is encrypted with your password. Enter it to apply changes.
    internal static let verifyPasswordDescription = T.tr("Localizable", "backup__verify_password_description", fallback: "iCloud backup is encrypted with your password. Enter it to apply changes.")
    /// Verify PIN
    internal static let verifyPin = T.tr("Localizable", "backup__verify_pin", fallback: "Verify PIN")
    /// Verifying password
    internal static let veryfingPassword = T.tr("Localizable", "backup__veryfing_password", fallback: "Verifying password")
    /// Warning! If you delete 2FAS Backup, you will also erase all tokens from other devices synced with this account. To preserve the tokens on other devices, please ensure that you've turned off the 2FAS Backup before the deletion.
    internal static let warningIntroduction = T.tr("Localizable", "backup__warning_introduction", fallback: "Warning! If you delete 2FAS Backup, you will also erase all tokens from other devices synced with this account. To preserve the tokens on other devices, please ensure that you've turned off the 2FAS Backup before the deletion.")
    /// Go to 2FAS Backup settings in 2FAS Auth on your iPhone/iPad and navigate to "Manage Paired Apple Watches". This option will be visible if the backup is synced. Scan the QR code from there.
    internal static let watchPairDescription = T.tr("Localizable", "backup__watch_pair_description", fallback: "Go to 2FAS Backup settings in 2FAS Auth on your iPhone/iPad and navigate to \"Manage Paired Apple Watches\". This option will be visible if the backup is synced. Scan the QR code from there.")
    /// Error while generating QR code
    internal static let watchPairQrError = T.tr("Localizable", "backup__watch_pair_qr_error", fallback: "Error while generating QR code")
    /// Pair your Apple Watch
    internal static let watchPairTitle = T.tr("Localizable", "backup__watch_pair_title", fallback: "Pair your Apple Watch")
    /// Pair device
    internal static let watchPairingAction = T.tr("Localizable", "backup__watch_pairing_action", fallback: "Pair device")
    /// Apple Watch
    internal static let watchPairingDefaultName = T.tr("Localizable", "backup__watch_pairing_default_name", fallback: "Apple Watch")
    /// Do you want to pair an Apple Watch with your iCloud backup? Enter the name for your device:
    internal static let watchPairingDescription = T.tr("Localizable", "backup__watch_pairing_description", fallback: "Do you want to pair an Apple Watch with your iCloud backup? Enter the name for your device:")
    /// Can't pair with the Watch now. Ensure the iCloud backup is enabled and synced using a password.
    internal static let watchPairingError = T.tr("Localizable", "backup__watch_pairing_error", fallback: "Can't pair with the Watch now. Ensure the iCloud backup is enabled and synced using a password.")
    /// Pairing with Apple Watch
    internal static let watchPairingTitle = T.tr("Localizable", "backup__watch_pairing_title", fallback: "Pairing with Apple Watch")
  }
  internal enum Browser {
    /// Do you want to share the 2FA Token for 
    internal static let _2faTokenRequestContent = T.tr("Localizable", "browser__2fa_token_request_content", fallback: "Do you want to share the 2FA Token for ")
    /// 2FA Token Request
    internal static let _2faTokenRequestTitle = T.tr("Localizable", "browser__2fa_token_request_title", fallback: "2FA Token Request")
    /// Add new
    internal static let addNew = T.tr("Localizable", "browser__add_new", fallback: "Add new")
    /// This Browser Extension is already paired with this device.
    internal static let alreadyPairedDescription = T.tr("Localizable", "browser__already_paired_description", fallback: "This Browser Extension is already paired with this device.")
    /// Already paired!
    internal static let alreadyPairedTitle = T.tr("Localizable", "browser__already_paired_title", fallback: "Already paired!")
    /// Browser extension
    internal static let browserExtension = T.tr("Localizable", "browser__browser_extension", fallback: "Browser extension")
    /// Browser Extensions settings
    internal static let browserExtensionSettings = T.tr("Localizable", "browser__browser_extension_settings", fallback: "Browser Extensions settings")
    /// Error while sending the code. %@
    internal static func codeFailure(_ p1: Any) -> String {
      return T.tr("Localizable", "browser__code_failure", String(describing: p1), fallback: "Error while sending the code. %@")
    }
    /// Token sent successfully!
    internal static let codeSuccessTitle = T.tr("Localizable", "browser__code_success_title", fallback: "Token sent successfully!")
    /// Contact support
    internal static let contactSupport = T.tr("Localizable", "browser__contact_support", fallback: "Contact support")
    /// The next time you use the browser extension to log in to %@, you'll be asked to pair this domain again.
    internal static func deletingExtensionPairingContent(_ p1: Any) -> String {
      return T.tr("Localizable", "browser__deleting_extension_pairing_content", String(describing: p1), fallback: "The next time you use the browser extension to log in to %@, you'll be asked to pair this domain again.")
    }
    /// Remove domain?
    internal static let deletingExtensionPairingTitle = T.tr("Localizable", "browser__deleting_extension_pairing_title", fallback: "Remove domain?")
    /// Are you sure you want to delete the paired device?
    internal static let deletingPairedDeviceContent = T.tr("Localizable", "browser__deleting_paired_device_content", fallback: "Are you sure you want to delete the paired device?")
    /// Deleting Paired Device
    internal static let deletingPairedDeviceTitle = T.tr("Localizable", "browser__deleting_paired_device_title", fallback: "Deleting Paired Device")
    /// Device nickname
    internal static let deviceName = T.tr("Localizable", "browser__device_name", fallback: "Device nickname")
    /// Forget this web browser
    internal static let forgetThisBrowser = T.tr("Localizable", "browser__forget_this_browser", fallback: "Forget this web browser")
    /// Install the 2FAS Auth browser extension on your desktop computer.
    internal static let infoDescriptionFirst = T.tr("Localizable", "browser__info_description_first", fallback: "Install the 2FAS Auth browser extension on your desktop computer.")
    /// Pair it with your 2FAS app.
    internal static let infoDescriptionSecond = T.tr("Localizable", "browser__info_description_second", fallback: "Pair it with your 2FAS app.")
    /// 2FAS Auth Browser extension
    internal static let infoTitle = T.tr("Localizable", "browser__info_title", fallback: "2FAS Auth Browser extension")
    /// More info:
    internal static let moreInfo = T.tr("Localizable", "browser__more_info", fallback: "More info:")
    /// https://www.2fas.com/be
    internal static let moreInfoLink = T.tr("Localizable", "browser__more_info_link", fallback: "https://www.2fas.com/be")
    /// 2fas.com/be
    internal static let moreInfoLinkTitle = T.tr("Localizable", "browser__more_info_link_title", fallback: "2fas.com/be")
    /// Name
    internal static let name = T.tr("Localizable", "browser__name", fallback: "Name")
    /// Pair manually
    internal static let pairManuallyCta = T.tr("Localizable", "browser__pair_manually_cta", fallback: "Pair manually")
    /// Pairing code
    internal static let pairManuallyHint = T.tr("Localizable", "browser__pair_manually_hint", fallback: "Pairing code")
    /// Pair with web browser
    internal static let pairWithWebBrowser = T.tr("Localizable", "browser__pair_with_web_browser", fallback: "Pair with web browser")
    /// Paired devices (web browsers)
    internal static let pairedDevicesBrowserTitle = T.tr("Localizable", "browser__paired_devices_browser_title", fallback: "Paired devices (web browsers)")
    /// List of paired domains.
    internal static let pairedDomainsListTitle = T.tr("Localizable", "browser__paired_domains_list_title", fallback: "List of paired domains.")
    /// Date paired
    internal static let pairingDate = T.tr("Localizable", "browser__pairing_date", fallback: "Date paired")
    /// This QR code wasn’t recognized, and 2FAS could not pair this device with the browser extension. Please try again.
    internal static let pairingFailedDescription = T.tr("Localizable", "browser__pairing_failed_description", fallback: "This QR code wasn’t recognized, and 2FAS could not pair this device with the browser extension. Please try again.")
    /// Pairing failed
    internal static let pairingFailedTitle = T.tr("Localizable", "browser__pairing_failed_title", fallback: "Pairing failed")
    /// 2FAS will send you a Push Notification whenever you log in to your online services using this web browser. You will no longer need to re-type your tokens for each use.
    internal static let pairingSuccessfulDescription = T.tr("Localizable", "browser__pairing_successful_description", fallback: "2FAS will send you a Push Notification whenever you log in to your online services using this web browser. You will no longer need to re-type your tokens for each use.")
    /// Pairing successful!
    internal static let pairingSuccessfulTitle = T.tr("Localizable", "browser__pairing_successful_title", fallback: "Pairing successful!")
    /// Pairing with browser
    internal static let pairingWithBrowser = T.tr("Localizable", "browser__pairing_with_browser", fallback: "Pairing with browser")
    /// To access functionality like the Browser Extension, the application needs access to Push Notifications. You can change this setting at any time in System Settings.
    internal static let pushNotificationsContent = T.tr("Localizable", "browser__push_notifications_content", fallback: "To access functionality like the Browser Extension, the application needs access to Push Notifications. You can change this setting at any time in System Settings.")
    /// Push Notifications
    internal static let pushNotificationsTitle = T.tr("Localizable", "browser__push_notifications_title", fallback: "Push Notifications")
    /// Browser request
    internal static let request = T.tr("Localizable", "browser__request", fallback: "Browser request")
    /// Request expired
    internal static let requestExpired = T.tr("Localizable", "browser__request_expired", fallback: "Request expired")
    /// %@ requested a 2FA Token for %@. Select the service to authorize and save it with this domain.
    internal static func requestSourceDescription(_ p1: Any, _ p2: Any) -> String {
      return T.tr("Localizable", "browser__request_source_description", String(describing: p1), String(describing: p2), fallback: "%@ requested a 2FA Token for %@. Select the service to authorize and save it with this domain.")
    }
    /// requested a 2FA Token for %@. Select the service to authorize and save it with this domain.
    internal static func requestSourceDescriptionIos(_ p1: Any) -> String {
      return T.tr("Localizable", "browser__request_source_description_ios", String(describing: p1), fallback: "requested a 2FA Token for %@. Select the service to authorize and save it with this domain.")
    }
    /// Your 2FAS app is already paired with this browser.
    internal static let resultErrorBrowserPaired = T.tr("Localizable", "browser__result_error_browser_paired", fallback: "Your 2FAS app is already paired with this browser.")
    /// Scan the QR code again
    internal static let resultErrorCta = T.tr("Localizable", "browser__result_error_cta", fallback: "Scan the QR code again")
    /// Save my choice
    internal static let saveChoice = T.tr("Localizable", "browser__save_choice", fallback: "Save my choice")
    /// The scanned QR code has an unsupported format. Please try again.
    internal static let scanErrorDialogMsgInvalidCode = T.tr("Localizable", "browser__scan_error_dialog_msg_invalid_code", fallback: "The scanned QR code has an unsupported format. Please try again.")
    /// Unknown error when scanning QR code. Please try again.
    internal static let scanErrorDialogMsgUnknown = T.tr("Localizable", "browser__scan_error_dialog_msg_unknown", fallback: "Unknown error when scanning QR code. Please try again.")
    /// Error
    internal static let scanErrorDialogTitle = T.tr("Localizable", "browser__scan_error_dialog_title", fallback: "Error")
    /// This nickname will help you identify this device among other devices paired with the 2FAS Auth Browser Extension
    internal static let thisDeviceFooter = T.tr("Localizable", "browser__this_device_footer", fallback: "This nickname will help you identify this device among other devices paired with the 2FAS Auth Browser Extension")
    /// Device nickname
    internal static let thisDeviceName = T.tr("Localizable", "browser__this_device_name", fallback: "Device nickname")
    /// <UNKOWN_NAME>
    internal static let unkownName = T.tr("Localizable", "browser__unkown_name", fallback: "<UNKOWN_NAME>")
  }
  internal enum Camera {
    /// The camera is unavailable because of system overload. Try rebooting the device
    internal static let cameraUnavailableTitle = T.tr("Localizable", "camera__camera_unavailable_title", fallback: "The camera is unavailable because of system overload. Try rebooting the device")
    /// Another app uses the camera. If closing other apps doesn't help, then reboot the device
    internal static let cameraUsedByOtherAppTitle = T.tr("Localizable", "camera__camera_used_by_other_app_title", fallback: "Another app uses the camera. If closing other apps doesn't help, then reboot the device")
    /// Can't initialize the camera. Try rebooting the device
    internal static let cantInitializeCameraGeneral = T.tr("Localizable", "camera__cant_initialize_camera_general", fallback: "Can't initialize the camera. Try rebooting the device")
    /// Can't initialize camera in Split View mode. Open app in full screen and try again
    internal static let cantInitializeCameraSplitView = T.tr("Localizable", "camera__cant_initialize_camera_split_view", fallback: "Can't initialize camera in Split View mode. Open app in full screen and try again")
  }
  internal enum Color {
    /// Brown
    internal static let brown = T.tr("Localizable", "color__brown", fallback: "Brown")
    /// Green
    internal static let green = T.tr("Localizable", "color__green", fallback: "Green")
    /// Indigo
    internal static let indigo = T.tr("Localizable", "color__indigo", fallback: "Indigo")
    /// Light blue
    internal static let lightBlue = T.tr("Localizable", "color__light_blue", fallback: "Light blue")
    /// Neutral
    internal static let neutral = T.tr("Localizable", "color__neutral", fallback: "Neutral")
    /// Orange
    internal static let orange = T.tr("Localizable", "color__orange", fallback: "Orange")
    /// Pink
    internal static let pink = T.tr("Localizable", "color__pink", fallback: "Pink")
    /// Purple
    internal static let purple = T.tr("Localizable", "color__purple", fallback: "Purple")
    /// Red
    internal static let red = T.tr("Localizable", "color__red", fallback: "Red")
    /// Turquoise
    internal static let turquoise = T.tr("Localizable", "color__turquoise", fallback: "Turquoise")
    /// Yellow
    internal static let yellow = T.tr("Localizable", "color__yellow", fallback: "Yellow")
  }
  internal enum Commons {
    /// 2FA Authenticator (2FAS App)
    internal static let _2fas = T.tr("Localizable", "commons__2fas", fallback: "2FA Authenticator (2FAS App)")
    /// 2FAS
    internal static let _2fasToolbar = T.tr("Localizable", "commons__2fas_toolbar", fallback: "2FAS")
    /// Add
    internal static let add = T.tr("Localizable", "commons__add", fallback: "Add")
    /// Apply
    internal static let apply = T.tr("Localizable", "commons__apply", fallback: "Apply")
    /// Approve
    internal static let approve = T.tr("Localizable", "commons__approve", fallback: "Approve")
    /// Best match
    internal static let bestMatch = T.tr("Localizable", "commons__best_match", fallback: "Best match")
    /// Point your camera at the screen to scan the QR code
    internal static let cameraTitle = T.tr("Localizable", "commons__camera_title", fallback: "Point your camera at the screen to scan the QR code")
    /// Cancel
    internal static let cancel = T.tr("Localizable", "commons__cancel", fallback: "Cancel")
    /// Check
    internal static let check = T.tr("Localizable", "commons__check", fallback: "Check")
    /// Clear
    internal static let clear = T.tr("Localizable", "commons__clear", fallback: "Clear")
    /// Close
    internal static let close = T.tr("Localizable", "commons__close", fallback: "Close")
    /// Continue
    internal static let `continue` = T.tr("Localizable", "commons__continue", fallback: "Continue")
    /// Copy
    internal static let copy = T.tr("Localizable", "commons__copy", fallback: "Copy")
    /// Customize
    internal static let customize = T.tr("Localizable", "commons__customize", fallback: "Customize")
    /// Delete
    internal static let delete = T.tr("Localizable", "commons__delete", fallback: "Delete")
    /// Deny
    internal static let deny = T.tr("Localizable", "commons__deny", fallback: "Deny")
    /// Dismiss
    internal static let dismiss = T.tr("Localizable", "commons__dismiss", fallback: "Dismiss")
    /// Done
    internal static let done = T.tr("Localizable", "commons__done", fallback: "Done")
    /// Edit
    internal static let edit = T.tr("Localizable", "commons__edit", fallback: "Edit")
    /// Enter code manually
    internal static let enterCodeManually = T.tr("Localizable", "commons__enter_code_manually", fallback: "Enter code manually")
    /// Error
    internal static let error = T.tr("Localizable", "commons__error", fallback: "Error")
    /// File creation failed
    internal static let fileCreationError = T.tr("Localizable", "commons__file_creation_error", fallback: "File creation failed")
    /// Go to Trash
    internal static let goToTrash = T.tr("Localizable", "commons__go_to_trash", fallback: "Go to Trash")
    /// Got it!
    internal static let gotIt = T.tr("Localizable", "commons__got_it", fallback: "Got it!")
    /// iCloud Backup password
    internal static let icloudBackupPassword = T.tr("Localizable", "commons__icloud_backup_password", fallback: "iCloud Backup password")
    /// Info
    internal static let info = T.tr("Localizable", "commons__info", fallback: "Info")
    /// Next
    internal static let next = T.tr("Localizable", "commons__next", fallback: "Next")
    /// No
    internal static let no = T.tr("Localizable", "commons__no", fallback: "No")
    /// No results
    internal static let noResults = T.tr("Localizable", "commons__no_results", fallback: "No results")
    /// Notice
    internal static let notice = T.tr("Localizable", "commons__notice", fallback: "Notice")
    /// Notifications
    internal static let notifications = T.tr("Localizable", "commons__notifications", fallback: "Notifications")
    /// Off
    internal static let off = T.tr("Localizable", "commons__off", fallback: "Off")
    /// OK
    internal static let ok = T.tr("Localizable", "commons__OK", fallback: "OK")
    /// On
    internal static let on = T.tr("Localizable", "commons__on", fallback: "On")
    /// Options
    internal static let optionsTitle = T.tr("Localizable", "commons__options_title", fallback: "Options")
    /// %d of %d
    internal static func pageOfPageTitle(_ p1: Int, _ p2: Int) -> String {
      return T.tr("Localizable", "commons__page_of_page_title", p1, p2, fallback: "%d of %d")
    }
    /// Pair
    internal static let pair = T.tr("Localizable", "commons__pair", fallback: "Pair")
    /// Proceed
    internal static let proceed = T.tr("Localizable", "commons__proceed", fallback: "Proceed")
    /// Rename
    internal static let rename = T.tr("Localizable", "commons__rename", fallback: "Rename")
    /// Retry
    internal static let retry = T.tr("Localizable", "commons__retry", fallback: "Retry")
    /// Save
    internal static let save = T.tr("Localizable", "commons__save", fallback: "Save")
    /// Scan QR code
    internal static let scanQrCode = T.tr("Localizable", "commons__scan_qr_code", fallback: "Scan QR code")
    /// Search
    internal static let search = T.tr("Localizable", "commons__search", fallback: "Search")
    /// Select
    internal static let select = T.tr("Localizable", "commons__select", fallback: "Select")
    /// Send
    internal static let send = T.tr("Localizable", "commons__send", fallback: "Send")
    /// Service
    internal static let service = T.tr("Localizable", "commons__service", fallback: "Service")
    /// Set
    internal static let `set` = T.tr("Localizable", "commons__set", fallback: "Set")
    /// Skip
    internal static let skip = T.tr("Localizable", "commons__skip", fallback: "Skip")
    /// Success
    internal static let success = T.tr("Localizable", "commons__success", fallback: "Success")
    /// Success!
    internal static let successEx = T.tr("Localizable", "commons__success_ex", fallback: "Success!")
    /// The provided text is too long (max. %d chars)
    internal static func textLongTitle(_ p1: Int) -> String {
      return T.tr("Localizable", "commons__text_long_title", p1, fallback: "The provided text is too long (max. %d chars)")
    }
    /// The provided text is too short (min. %d chars)
    internal static func textShortTitle(_ p1: Int) -> String {
      return T.tr("Localizable", "commons__text_short_title", p1, fallback: "The provided text is too short (min. %d chars)")
    }
    /// Tokens
    internal static let tokens = T.tr("Localizable", "commons__tokens", fallback: "Tokens")
    /// Try again
    internal static let tryAgain = T.tr("Localizable", "commons__try_again", fallback: "Try again")
    /// Understood
    internal static let understood = T.tr("Localizable", "commons__understood", fallback: "Understood")
    /// Unknown error occurred! Try again!
    internal static let unknownError = T.tr("Localizable", "commons__unknown_error", fallback: "Unknown error occurred! Try again!")
    /// Warning
    internal static let warning = T.tr("Localizable", "commons__warning", fallback: "Warning")
    /// Yes
    internal static let yes = T.tr("Localizable", "commons__yes", fallback: "Yes")
  }
  internal enum Error {
    /// Cloud backup is encrypted. Update the app to support this feature
    internal static let cloudBackupEncryptedNotSupported = T.tr("Localizable", "error__cloud_backup_encrypted_not_supported", fallback: "Cloud backup is encrypted. Update the app to support this feature")
    /// Cloud backup has been migrated to the new version. Update the app
    internal static let cloudBackupNewerVersion = T.tr("Localizable", "error__cloud_backup_newer_version", fallback: "Cloud backup has been migrated to the new version. Update the app")
    /// It appears that either you've run out of disk space now, or such an event in the past damaged the database
    internal static let outOfDiskSpace = T.tr("Localizable", "error__out_of_disk_space", fallback: "It appears that either you've run out of disk space now, or such an event in the past damaged the database")
  }
  internal enum Errors {
    /// Input can not be empty
    internal static let inputEmpty = T.tr("Localizable", "errors__input_empty", fallback: "Input can not be empty")
    /// Input must be an integer number
    internal static let inputIntegerNumber = T.tr("Localizable", "errors__input_integer_number", fallback: "Input must be an integer number")
    /// Input must be a number
    internal static let inputNumber = T.tr("Localizable", "errors__input_number", fallback: "Input must be a number")
    /// Input is too long. Limit: %d
    internal static func inputTooLong(_ p1: Int) -> String {
      return T.tr("Localizable", "errors__input_too_long", p1, fallback: "Input is too long. Limit: %d")
    }
    /// No application that supports this link
    internal static let noApp = T.tr("Localizable", "errors__no_app", fallback: "No application that supports this link")
  }
  internal enum Exportwarning {
    /// Export to file
    internal static let ctaFile = T.tr("Localizable", "exportwarning__cta_file", fallback: "Export to file")
    /// Export as QR codes
    internal static let ctaQr = T.tr("Localizable", "exportwarning__cta_qr", fallback: "Export as QR codes")
    /// You are about to export all of your 2FA Tokens, including their Secret Keys, into an unencrypted file. Anyone with access to this file can use it to take control of your accounts. Please keep it safe.
    internal static let descriptionFile = T.tr("Localizable", "exportwarning__description_file", fallback: "You are about to export all of your 2FA Tokens, including their Secret Keys, into an unencrypted file. Anyone with access to this file can use it to take control of your accounts. Please keep it safe.")
    /// You are about to export all of your 2FA Tokens into an unencrypted ZIP file with QR codes inside. Those QR codes can be used to take control of your accounts. Please keep them safe.
    internal static let descriptionQr = T.tr("Localizable", "exportwarning__description_qr", fallback: "You are about to export all of your 2FA Tokens into an unencrypted ZIP file with QR codes inside. Those QR codes can be used to take control of your accounts. Please keep them safe.")
    /// Export Tokens to file
    internal static let titleFile = T.tr("Localizable", "exportwarning__title_file", fallback: "Export Tokens to file")
    /// Export Tokens as QR codes
    internal static let titleQr = T.tr("Localizable", "exportwarning__title_qr", fallback: "Export Tokens as QR codes")
    /// I understand the risk
    internal static let toggle = T.tr("Localizable", "exportwarning__toggle", fallback: "I understand the risk")
  }
  internal enum Extension {
    /// Approve
    internal static let approve = T.tr("Localizable", "extension__approve", fallback: "Approve")
    /// Authorize
    internal static let authorize = T.tr("Localizable", "extension__authorize", fallback: "Authorize")
    /// Cancel
    internal static let cancel = T.tr("Localizable", "extension__cancel", fallback: "Cancel")
    /// Error occurred when sending code
    internal static let codeSentErrorMsg = T.tr("Localizable", "extension__code_sent_error_msg", fallback: "Error occurred when sending code")
    /// Code sent successfully
    internal static let codeSentMsg = T.tr("Localizable", "extension__code_sent_msg", fallback: "Code sent successfully")
    /// Continue to app
    internal static let continueToApp = T.tr("Localizable", "extension__continue_to_app", fallback: "Continue to app")
    /// Deny
    internal static let deny = T.tr("Localizable", "extension__deny", fallback: "Deny")
    /// Dismiss
    internal static let dismiss = T.tr("Localizable", "extension__dismiss", fallback: "Dismiss")
    /// Error
    internal static let error = T.tr("Localizable", "extension__error", fallback: "Error")
    /// There's a connection problem
    internal static let errorNoInternet = T.tr("Localizable", "extension__error_no_internet", fallback: "There's a connection problem")
    /// For Browser Extension to work, please add services to the 2FAS app
    internal static let errorNoServices = T.tr("Localizable", "extension__error_no_services", fallback: "For Browser Extension to work, please add services to the 2FAS app")
    /// Open the app and check if Browser Extension is properly paired
    internal static let errorOpenTheApp = T.tr("Localizable", "extension__error_open_the_app", fallback: "Open the app and check if Browser Extension is properly paired")
    /// Error while sending the Token
    internal static let errorWhileSending = T.tr("Localizable", "extension__error_while_sending", fallback: "Error while sending the Token")
    /// Your services are unavailable right now. Open 2FAS Auth and try again.
    internal static let localDataUnavailable = T.tr("Localizable", "extension__local_data_unavailable", fallback: "Your services are unavailable right now. Open 2FAS Auth and try again.")
    /// Open the app and select a service for this domain
    internal static let notPairedContent = T.tr("Localizable", "extension__not_paired_content", fallback: "Open the app and select a service for this domain")
    /// This website is not paired
    internal static let notPairedTitle = T.tr("Localizable", "extension__not_paired_title", fallback: "This website is not paired")
    /// Request sent
    internal static let requestSent = T.tr("Localizable", "extension__request_sent", fallback: "Request sent")
    /// %@ requested 2FAS Token for %@
    internal static func sendQuestionContent(_ p1: Any, _ p2: Any) -> String {
      return T.tr("Localizable", "extension__send_question_content", String(describing: p1), String(describing: p2), fallback: "%@ requested 2FAS Token for %@")
    }
    /// Send Token?
    internal static let sendQuestionTitle = T.tr("Localizable", "extension__send_question_title", fallback: "Send Token?")
    /// All services
    internal static let servicesAllHeader = T.tr("Localizable", "extension__services_all_header", fallback: "All services")
    /// Other services
    internal static let servicesOtherHeader = T.tr("Localizable", "extension__services_other_header", fallback: "Other services")
    /// Suggested
    internal static let servicesSuggestedHeader = T.tr("Localizable", "extension__services_suggested_header", fallback: "Suggested")
    /// Please try again
    internal static let tryAgain = T.tr("Localizable", "extension__try_again", fallback: "Please try again")
  }
  internal enum Externalimport {
    /// Export your accounts from Aegis to an unencrypted JSON file and upload it using the "Choose JSON file" button. Remember to remove the file after a successful import.
    internal static let aegisMsg = T.tr("Localizable", "externalimport__aegis_msg", fallback: "Export your accounts from Aegis to an unencrypted JSON file and upload it using the \"Choose JSON file\" button. Remember to remove the file after a successful import.")
    /// This JSON file allows you to import Tokens from Aegis.
    internal static let aegisSuccessMsg = T.tr("Localizable", "externalimport__aegis_success_msg", fallback: "This JSON file allows you to import Tokens from Aegis.")
    /// Importing 2FA Tokens from Aegis app
    internal static let aegisTitle = T.tr("Localizable", "externalimport__aegis_title", fallback: "Importing 2FA Tokens from Aegis app")
    /// Export your accounts from andOTP to an unencrypted JSON file and upload it using the "Choose JSON file" button. Remember to remove the file after a successful import.
    internal static let andotpMsg = T.tr("Localizable", "externalimport__andotp_msg", fallback: "Export your accounts from andOTP to an unencrypted JSON file and upload it using the \"Choose JSON file\" button. Remember to remove the file after a successful import.")
    /// This JSON file allows you to import Tokens from andOTP.
    internal static let andotpSuccessMsg = T.tr("Localizable", "externalimport__andotp_success_msg", fallback: "This JSON file allows you to import Tokens from andOTP.")
    /// Importing 2FA Tokens from andOTP app
    internal static let andotpTitle = T.tr("Localizable", "externalimport__andotp_title", fallback: "Importing 2FA Tokens from andOTP app")
    /// Stratum (Authenticator Pro)
    internal static let authenticatorpro = T.tr("Localizable", "externalimport__authenticatorpro", fallback: "Stratum (Authenticator Pro)")
    /// Export your accounts from Authenticator Pro to an unencrypted text file and upload it using the "Choose text file" button. Remember to remove the file after a successful import.
    internal static let authenticatorproMsg = T.tr("Localizable", "externalimport__authenticatorpro_msg", fallback: "Export your accounts from Authenticator Pro to an unencrypted text file and upload it using the \"Choose text file\" button. Remember to remove the file after a successful import.")
    /// This text file allows you to import Tokens from Authenticator Pro.
    internal static let authenticatorproSuccessMsg = T.tr("Localizable", "externalimport__authenticatorpro_success_msg", fallback: "This text file allows you to import Tokens from Authenticator Pro.")
    /// Importing 2FA Tokens from Authenticator Pro app
    internal static let authenticatorproTitle = T.tr("Localizable", "externalimport__authenticatorpro_title", fallback: "Importing 2FA Tokens from Authenticator Pro app")
    /// Export your accounts from Bitwarden Authenticator to an unencrypted JSON or CSV file and upload it using the "Choose file" button. Remember to remove the file after a successful import.
    internal static let bitwardenMsg = T.tr("Localizable", "externalimport__bitwarden_msg", fallback: "Export your accounts from Bitwarden Authenticator to an unencrypted JSON or CSV file and upload it using the \"Choose file\" button. Remember to remove the file after a successful import.")
    /// This file allows you to import Tokens from Bitwarden.
    internal static let bitwardenSuccessMsg = T.tr("Localizable", "externalimport__bitwarden_success_msg", fallback: "This file allows you to import Tokens from Bitwarden.")
    /// Importing 2FA Tokens from Bitwarden app
    internal static let bitwardenTitle = T.tr("Localizable", "externalimport__bitwarden_title", fallback: "Importing 2FA Tokens from Bitwarden app")
    /// Choose CSV file
    internal static let chooseCsvCta = T.tr("Localizable", "externalimport__choose_csv_cta", fallback: "Choose CSV file")
    /// Choose JSON or CSV file
    internal static let chooseJsonCsvCta = T.tr("Localizable", "externalimport__choose_json_csv_cta", fallback: "Choose JSON or CSV file")
    /// Choose JSON file
    internal static let chooseJsonCta = T.tr("Localizable", "externalimport__choose_json_cta", fallback: "Choose JSON file")
    /// Choose text file
    internal static let chooseTxtCta = T.tr("Localizable", "externalimport__choose_txt_cta", fallback: "Choose text file")
    /// Export your accounts from Ente Auth to a plain text file and upload it using the "Choose text file" button. Remember to remove the file after a successful import.
    internal static let enteMsg = T.tr("Localizable", "externalimport__ente_msg", fallback: "Export your accounts from Ente Auth to a plain text file and upload it using the \"Choose text file\" button. Remember to remove the file after a successful import.")
    /// This text file allows you to import Tokens from Ente Auth.
    internal static let enteSuccessMsg = T.tr("Localizable", "externalimport__ente_success_msg", fallback: "This text file allows you to import Tokens from Ente Auth.")
    /// Importing 2FA Tokens from Ente Auth app
    internal static let enteTitle = T.tr("Localizable", "externalimport__ente_title", fallback: "Importing 2FA Tokens from Ente Auth app")
    /// This QR code has already been scanned
    internal static let gaBatchAlreadyScanned = T.tr("Localizable", "externalimport__ga_batch_already_scanned", fallback: "This QR code has already been scanned")
    /// This QR code belongs to a different export
    internal static let gaBatchDifferentExport = T.tr("Localizable", "externalimport__ga_batch_different_export", fallback: "This QR code belongs to a different export")
    /// Import Tokens
    internal static let gaBatchImportCta = T.tr("Localizable", "externalimport__ga_batch_import_cta", fallback: "Import Tokens")
    /// Your Google Authenticator export consists of %d QR codes. Scan all of them to import all your Tokens.
    internal static func gaBatchMsg(_ p1: Int) -> String {
      return T.tr("Localizable", "externalimport__ga_batch_msg", p1, fallback: "Your Google Authenticator export consists of %d QR codes. Scan all of them to import all your Tokens.")
    }
    /// Not scanned yet
    internal static let gaBatchNotScanned = T.tr("Localizable", "externalimport__ga_batch_not_scanned", fallback: "Not scanned yet")
    /// Pick next QR code
    internal static let gaBatchPickCta = T.tr("Localizable", "externalimport__ga_batch_pick_cta", fallback: "Pick next QR code")
    /// %1$d of %2$d scanned
    internal static func gaBatchProgress(_ p1: Int, _ p2: Int) -> String {
      return T.tr("Localizable", "externalimport__ga_batch_progress", p1, p2, fallback: "%1$d of %2$d scanned")
    }
    /// QR code %1$d of %2$d
    internal static func gaBatchQrCode(_ p1: Int, _ p2: Int) -> String {
      return T.tr("Localizable", "externalimport__ga_batch_qr_code", p1, p2, fallback: "QR code %1$d of %2$d")
    }
    /// Could not find a QR code in this image
    internal static let gaBatchReadError = T.tr("Localizable", "externalimport__ga_batch_read_error", fallback: "Could not find a QR code in this image")
    /// Scan next QR code
    internal static let gaBatchScanCta = T.tr("Localizable", "externalimport__ga_batch_scan_cta", fallback: "Scan next QR code")
    /// Scanned · %d Tokens
    internal static func gaBatchScanned(_ p1: Int) -> String {
      return T.tr("Localizable", "externalimport__ga_batch_scanned", p1, fallback: "Scanned · %d Tokens")
    }
    /// Multiple QR codes detected
    internal static let gaBatchTitle = T.tr("Localizable", "externalimport__ga_batch_title", fallback: "Multiple QR codes detected")
    /// This QR code allows importing Tokens from Google Authenticator.
    internal static let gaSuccessMsg = T.tr("Localizable", "externalimport__ga_success_msg", fallback: "This QR code allows importing Tokens from Google Authenticator.")
    /// Importing 2FA Tokens from Google Authenticator app
    internal static let gaTitle = T.tr("Localizable", "externalimport__ga_title", fallback: "Importing 2FA Tokens from Google Authenticator app")
    /// Import Tokens from Aegis
    internal static let infoAegisTitle = T.tr("Localizable", "externalimport__info_aegis_title", fallback: "Import Tokens from Aegis")
    /// Import Tokens from andOTP
    internal static let infoAndotpTitle = T.tr("Localizable", "externalimport__info_andotp_title", fallback: "Import Tokens from andOTP")
    /// Import Tokens from Authenticator Pro
    internal static let infoAuthenticatorproTitle = T.tr("Localizable", "externalimport__info_authenticatorpro_title", fallback: "Import Tokens from Authenticator Pro")
    /// Import Tokens from Bitwarden
    internal static let infoBitwardenTitle = T.tr("Localizable", "externalimport__info_bitwarden_title", fallback: "Import Tokens from Bitwarden")
    /// Import Tokens from Ente Auth
    internal static let infoEnteTitle = T.tr("Localizable", "externalimport__info_ente_title", fallback: "Import Tokens from Ente Auth")
    /// Import Tokens from Google Authenticator
    internal static let infoGoogleAuthenticatorTitle = T.tr("Localizable", "externalimport__info_google_authenticator_title", fallback: "Import Tokens from Google Authenticator")
    /// Import Tokens from LastPass
    internal static let infoLastpassTitle = T.tr("Localizable", "externalimport__info_lastpass_title", fallback: "Import Tokens from LastPass")
    /// Import Tokens from 1Password
    internal static let infoOnepasswordTitle = T.tr("Localizable", "externalimport__info_onepassword_title", fallback: "Import Tokens from 1Password")
    /// Import Tokens from Proton Authenticator
    internal static let infoProtonTitle = T.tr("Localizable", "externalimport__info_proton_title", fallback: "Import Tokens from Proton Authenticator")
    /// Import Tokens from Raivo OTP
    internal static let infoRaivoTitle = T.tr("Localizable", "externalimport__info_raivo_title", fallback: "Import Tokens from Raivo OTP")
    /// Export your accounts from LastPass to an unencrypted JSON file and upload it using the "Choose JSON file" button. Remember to remove the file after a successful import.
    internal static let lastpassMsg = T.tr("Localizable", "externalimport__lastpass_msg", fallback: "Export your accounts from LastPass to an unencrypted JSON file and upload it using the \"Choose JSON file\" button. Remember to remove the file after a successful import.")
    /// This JSON file allows you to import Tokens from LastPass.
    internal static let lastpassSuccessMsg = T.tr("Localizable", "externalimport__lastpass_success_msg", fallback: "This JSON file allows you to import Tokens from LastPass.")
    /// Importing 2FA Tokens from LastPass app
    internal static let lastpassTitle = T.tr("Localizable", "externalimport__lastpass_title", fallback: "Importing 2FA Tokens from LastPass app")
    /// However, there are no services that could be imported.
    internal static let noTokensMsg = T.tr("Localizable", "externalimport__no_tokens_msg", fallback: "However, there are no services that could be imported.")
    /// Export your accounts from 1Password to a CSV file and upload it using the "Choose CSV file" button. Remember to remove the file after a successful import.
    internal static let onepasswordMsg = T.tr("Localizable", "externalimport__onepassword_msg", fallback: "Export your accounts from 1Password to a CSV file and upload it using the \"Choose CSV file\" button. Remember to remove the file after a successful import.")
    /// This CSV file allows you to import Tokens from 1Password.
    internal static let onepasswordSuccessMsg = T.tr("Localizable", "externalimport__onepassword_success_msg", fallback: "This CSV file allows you to import Tokens from 1Password.")
    /// Importing 2FA Tokens from 1Password app
    internal static let onepasswordTitle = T.tr("Localizable", "externalimport__onepassword_title", fallback: "Importing 2FA Tokens from 1Password app")
    /// Export your accounts from Proton Authenticator to a JSON file and upload it using the "Choose JSON file" button. Remember to remove the file after a successful import.
    internal static let protonMsg = T.tr("Localizable", "externalimport__proton_msg", fallback: "Export your accounts from Proton Authenticator to a JSON file and upload it using the \"Choose JSON file\" button. Remember to remove the file after a successful import.")
    /// This JSON file allows you to import Tokens from Proton Authenticator.
    internal static let protonSuccessMsg = T.tr("Localizable", "externalimport__proton_success_msg", fallback: "This JSON file allows you to import Tokens from Proton Authenticator.")
    /// Importing 2FA Tokens from Proton Authenticator app
    internal static let protonTitle = T.tr("Localizable", "externalimport__proton_title", fallback: "Importing 2FA Tokens from Proton Authenticator app")
    /// Use the "Export OTPs to ZIP archive" option in Raivo's Settings, save a ZIP file, extract it and import the JSON file using the "Choose JSON file" button.
    internal static let raivoMsg = T.tr("Localizable", "externalimport__raivo_msg", fallback: "Use the \"Export OTPs to ZIP archive\" option in Raivo's Settings, save a ZIP file, extract it and import the JSON file using the \"Choose JSON file\" button.")
    /// This JSON file allows importing Tokens from Raivo.
    internal static let raivoSuccessMsg = T.tr("Localizable", "externalimport__raivo_success_msg", fallback: "This JSON file allows importing Tokens from Raivo.")
    /// Importing 2FA Tokens from Raivo app
    internal static let raivoTitle = T.tr("Localizable", "externalimport__raivo_title", fallback: "Importing 2FA Tokens from Raivo app")
    /// Could not read any Tokens. Try to select a different file.
    internal static let readError = T.tr("Localizable", "externalimport__read_error", fallback: "Could not read any Tokens. Try to select a different file.")
  }
  internal enum Fingerprint {
    /// Biometric login is disabled due to changes in system fingerprint settings
    internal static let biometricInvalidated = T.tr("Localizable", "fingerprint__biometric_invalidated", fallback: "Biometric login is disabled due to changes in system fingerprint settings")
    /// Confirm Fingerprint to continue.
    internal static let confirmTitle = T.tr("Localizable", "fingerprint__confirm_title", fallback: "Confirm Fingerprint to continue.")
    /// Use PIN this time
    internal static let usePinTitle = T.tr("Localizable", "fingerprint__use_pin_title", fallback: "Use PIN this time")
    /// Verifying…
    internal static let verifying = T.tr("Localizable", "fingerprint__verifying", fallback: "Verifying…")
  }
  internal enum Guides {
    /// 2FAS guide
    internal static let guideInitTitle = T.tr("Localizable", "guides__guide_init_title", fallback: "2FAS guide")
    /// 2FAS for %@
    internal static func guideTitle(_ p1: Any) -> String {
      return T.tr("Localizable", "guides__guide_title", String(describing: p1), fallback: "2FAS for %@")
    }
    /// Universal 2FA Guide
    internal static let guideUniversalTitle = T.tr("Localizable", "guides__guide_universal_title", fallback: "Universal 2FA Guide")
    /// Request
    internal static let requestService = T.tr("Localizable", "guides__request_service", fallback: "Request")
    /// Select service to pair with the 2FAS app
    internal static let selectDescription = T.tr("Localizable", "guides__select_description", fallback: "Select service to pair with the 2FAS app")
    /// Do you want to provide 2FA guides for your service?
    internal static let selectProvideGuide = T.tr("Localizable", "guides__select_provide_guide", fallback: "Do you want to provide 2FA guides for your service?")
    /// Apply now
    internal static let selectProvideGuideCta = T.tr("Localizable", "guides__select_provide_guide_cta", fallback: "Apply now")
    /// Browse services
    internal static let selectTitle = T.tr("Localizable", "guides__select_title", fallback: "Browse services")
    /// Step %d
    internal static func stepNumber(_ p1: Int) -> String {
      return T.tr("Localizable", "guides__step_number", p1, fallback: "Step %d")
    }
  }
  internal enum Home {
    /// Not now
    internal static let appReviewDismiss = T.tr("Localizable", "home__app_review_dismiss", fallback: "Not now")
    /// If the app has been useful to you, please take a moment to rate it. It really helps us out!
    internal static let appReviewMsg = T.tr("Localizable", "home__app_review_msg", fallback: "If the app has been useful to you, please take a moment to rate it. It really helps us out!")
    /// Rate
    internal static let appReviewRate = T.tr("Localizable", "home__app_review_rate", fallback: "Rate")
    /// Enjoying 2FAS Auth?
    internal static let appReviewTitle = T.tr("Localizable", "home__app_review_title", fallback: "Enjoying 2FAS Auth?")
  }
  internal enum Introduction {
    /// In the next step, you'll be asked to choose your Google Drive account, where the 2FA Tokens will be stored safely.
    internal static let backupDescription = T.tr("Localizable", "introduction__backup_description", fallback: "In the next step, you'll be asked to choose your Google Drive account, where the 2FA Tokens will be stored safely.")
    /// Backup
    internal static let backupHeader = T.tr("Localizable", "introduction__backup_header", fallback: "Backup")
    /// Learn more about backup
    internal static let backupIcloudCta = T.tr("Localizable", "introduction__backup_icloud_cta", fallback: "Learn more about backup")
    /// 2FAS uses iCloud for secure backup and sync of your 2FA Tokens. The encrypted backup data is stored in iCloud, accessible only by the 2FAS app. Additionally, this feature aids with Token recovery and syncing across iOS devices.
    internal static let backupIcloudDescription = T.tr("Localizable", "introduction__backup_icloud_description", fallback: "2FAS uses iCloud for secure backup and sync of your 2FA Tokens. The encrypted backup data is stored in iCloud, accessible only by the 2FAS app. Additionally, this feature aids with Token recovery and syncing across iOS devices.")
    /// It is enabled by default and can be disabled at any time in the app's backup settings.
    internal static let backupIcloudDescriptionNote = T.tr("Localizable", "introduction__backup_icloud_description_note", fallback: "It is enabled by default and can be disabled at any time in the app's backup settings.")
    /// Secure sync and backup
    internal static let backupIcloudTitle = T.tr("Localizable", "introduction__backup_icloud_title", fallback: "Secure sync and backup")
    /// Google Drive sync turned on successfully!
    internal static let backupSuccess = T.tr("Localizable", "introduction__backup_success", fallback: "Google Drive sync turned on successfully!")
    /// I'll take the risk, no backup
    internal static let backupTakeRiskCta = T.tr("Localizable", "introduction__backup_take_risk_cta", fallback: "I'll take the risk, no backup")
    /// Welcome to
    internal static let call1 = T.tr("Localizable", "introduction__call_1", fallback: "Welcome to")
    /// 2FAS Auth
    internal static let call2 = T.tr("Localizable", "introduction__call_2", fallback: "2FAS Auth")
    /// Choose QR code
    internal static let chooseQrCode = T.tr("Localizable", "introduction__choose_qr_code", fallback: "Choose QR code")
    /// Pair your online service account with 2FAS or import your Tokens
    internal static let descriptionTitle = T.tr("Localizable", "introduction__description_title", fallback: "Pair your online service account with 2FAS or import your Tokens")
    /// Export your accounts from Google Authenticator to a QR code using the "Transfer Accounts" option. Then using another device, take a picture of the exported QR code, send it to your device (or make a screenshot if possible), and use the "Choose QR code" option below. If you're importing codes from another device, use the "Scan QR code" button instead.
    internal static let googleAuthenticatorImportProcess = T.tr("Localizable", "introduction__google_authenticator_import_process", fallback: "Export your accounts from Google Authenticator to a QR code using the \"Transfer Accounts\" option. Then using another device, take a picture of the exported QR code, send it to your device (or make a screenshot if possible), and use the \"Choose QR code\" option below. If you're importing codes from another device, use the \"Scan QR code\" button instead.")
    /// Import 2FAS backup file
    internal static let import2fasTitle = T.tr("Localizable", "introduction__import_2fas_title", fallback: "Import 2FAS backup file")
    /// Import from external app
    internal static let importExternalApp = T.tr("Localizable", "introduction__import_external_app", fallback: "Import from external app")
    /// Import from Google Authenticator
    internal static let importGoogleAuthenticator = T.tr("Localizable", "introduction__import_google_authenticator", fallback: "Import from Google Authenticator")
    /// Your phone has just become a private and secured key to your online services thanks to the 2FAS app - trusted by over 10 million users worldwide.
    internal static let page1Content = T.tr("Localizable", "introduction__page_1_content", fallback: "Your phone has just become a private and secured key to your online services thanks to the 2FAS app - trusted by over 10 million users worldwide.")
    /// You are awesome!
    internal static let page1Title = T.tr("Localizable", "introduction__page_1_title", fallback: "You are awesome!")
    /// Pair 2FAS with your online services. Activate two-factor security in seconds with your QR code.
    internal static let page2Content = T.tr("Localizable", "introduction__page_2_content", fallback: "Pair 2FAS with your online services. Activate two-factor security in seconds with your QR code.")
    /// Simple
    internal static let page2Title = T.tr("Localizable", "introduction__page_2_title", fallback: "Simple")
    /// 2FAS respects and protects your privacy. This app will never collect, process, or use any of your personal data.
    internal static let page3Content = T.tr("Localizable", "introduction__page_3_content", fallback: "2FAS respects and protects your privacy. This app will never collect, process, or use any of your personal data.")
    /// Private
    internal static let page3Title = T.tr("Localizable", "introduction__page_3_title", fallback: "Private")
    /// Your Tokens are stored offline via the device storage, so remember to back up your services! Use Google Drive Sync and PIN to protect against unauthorized access and device damage.
    internal static let page4ContentAndroid = T.tr("Localizable", "introduction__page_4_content_android", fallback: "Your Tokens are stored offline via the device storage, so remember to back up your services! Use Google Drive Sync and PIN to protect against unauthorized access and device damage.")
    /// Your Tokens are stored offline via the device storage, so remember to back up your services! Use iCloud Sync and a PIN to protect against unauthorized access and device damage.
    internal static let page4ContentIos = T.tr("Localizable", "introduction__page_4_content_ios", fallback: "Your Tokens are stored offline via the device storage, so remember to back up your services! Use iCloud Sync and a PIN to protect against unauthorized access and device damage.")
    /// Secure
    internal static let page4Title = T.tr("Localizable", "introduction__page_4_title", fallback: "Secure")
    /// Pair new service
    internal static let pairNewService = T.tr("Localizable", "introduction__pair_new_service", fallback: "Pair new service")
    /// Scan QR code
    internal static let scanQrCode = T.tr("Localizable", "introduction__scan_qr_code", fallback: "Scan QR code")
    /// Start using 2FAS
    internal static let title = T.tr("Localizable", "introduction__title", fallback: "Start using 2FAS")
    /// Terms of service
    internal static let tos = T.tr("Localizable", "introduction__tos", fallback: "Terms of service")
    /// Not sure what to do?
    internal static let whatToDo = T.tr("Localizable", "introduction__what_to_do", fallback: "Not sure what to do?")
  }
  internal enum Login {
    /// Hello again!
    internal static let helloHeader = T.tr("Localizable", "login__hello_header", fallback: "Hello again!")
    /// Hello there!
    internal static let helloHeader1 = T.tr("Localizable", "login__hello_header_1", fallback: "Hello there!")
    /// Welcome back!
    internal static let helloHeader2 = T.tr("Localizable", "login__hello_header_2", fallback: "Welcome back!")
    /// Good to see you again!
    internal static let helloHeader3 = T.tr("Localizable", "login__hello_header_3", fallback: "Good to see you again!")
    /// Hi!
    internal static let helloHeader4 = T.tr("Localizable", "login__hello_header_4", fallback: "Hi!")
  }
  internal enum NewVersion {
    /// A new version of 2FAS is available on Google Store. Update now!
    internal static let newVersionMessageAndroid = T.tr("Localizable", "new_version__new_version_message_android", fallback: "A new version of 2FAS is available on Google Store. Update now!")
    /// A new version of 2FAS is available on App Store. Update now!
    internal static let newVersionMessageIos = T.tr("Localizable", "new_version__new_version_message_ios", fallback: "A new version of 2FAS is available on App Store. Update now!")
    /// New version
    internal static let newVersionTitle = T.tr("Localizable", "new_version__new_version_title", fallback: "New version")
    /// Skip this version
    internal static let skipTitle = T.tr("Localizable", "new_version__skip_title", fallback: "Skip this version")
    /// Update now
    internal static let updateAction = T.tr("Localizable", "new_version__update_action", fallback: "Update now")
    /// Update later
    internal static let updateLater = T.tr("Localizable", "new_version__update_later", fallback: "Update later")
  }
  internal enum Notifications {
    /// Would you like to add this code: %@?
    internal static func addCodeQuestionTitle(_ p1: Any) -> String {
      return T.tr("Localizable", "notifications__add_code_question_title", String(describing: p1), fallback: "Would you like to add this code: %@?")
    }
    /// Adding a new code
    internal static let addingCode = T.tr("Localizable", "notifications__adding_code", fallback: "Adding a new code")
    /// Counter Copied
    internal static let counterCopied = T.tr("Localizable", "notifications__counter_copied", fallback: "Counter Copied")
    /// Link Copied
    internal static let linkCopied = T.tr("Localizable", "notifications__link_copied", fallback: "Link Copied")
    /// Next Token Copied
    internal static let nextTokenCopied = T.tr("Localizable", "notifications__next_token_copied", fallback: "Next Token Copied")
    /// No notifications
    internal static let noNotifications = T.tr("Localizable", "notifications__no_notifications", fallback: "No notifications")
    /// Service already modified in Backup
    internal static let serviceAlreadyModifiedTitle = T.tr("Localizable", "notifications__service_already_modified_title", fallback: "Service already modified in Backup")
    /// Service already removed from Backup
    internal static let serviceAlreadyRemovedTitle = T.tr("Localizable", "notifications__service_already_removed_title", fallback: "Service already removed from Backup")
    /// Secret Key Copied
    internal static let serviceKeyCopied = T.tr("Localizable", "notifications__service_key_copied", fallback: "Secret Key Copied")
    /// This Token is already present on the list
    internal static let tokenAlreadyAdded = T.tr("Localizable", "notifications__token_already_added", fallback: "This Token is already present on the list")
    /// Token Copied
    internal static let tokenCopied = T.tr("Localizable", "notifications__token_copied", fallback: "Token Copied")
  }
  internal enum Permissions {
    /// Camera Permission
    internal static let cameraPermission = T.tr("Localizable", "permissions__camera_permission", fallback: "Camera Permission")
    /// Camera permission is required to scan QR codes. If you want to use this feature go to Application Information and Permissions and Enable Camera.
    internal static let cameraPermissionDescription = T.tr("Localizable", "permissions__camera_permission_description", fallback: "Camera permission is required to scan QR codes. If you want to use this feature go to Application Information and Permissions and Enable Camera.")
    /// Open Settings
    internal static let openSettings = T.tr("Localizable", "permissions__open_settings", fallback: "Open Settings")
  }
  internal enum Restore {
    /// Application restoration
    internal static let applicationRestoration = T.tr("Localizable", "restore__application_restoration", fallback: "Application restoration")
    /// If you do not have a backup and reset the app, you will lose access to all your 2FA codes and all secured accounts.
    internal static let backupAdvice = T.tr("Localizable", "restore__backup_advice", fallback: "If you do not have a backup and reset the app, you will lose access to all your 2FA codes and all secured accounts.")
    /// If you have a backup, take it easy, you'll be able to restore all your codes.
    internal static let backupTitle = T.tr("Localizable", "restore__backup_title", fallback: "If you have a backup, take it easy, you'll be able to restore all your codes.")
    /// How to restore 2FAS app?
    internal static let howToRestore = T.tr("Localizable", "restore__how_to_restore", fallback: "How to restore 2FAS app?")
    /// If you have forgotten the PIN or want to reset the 2FAS app, you have to reinstall it.
    internal static let resetPinTitle = T.tr("Localizable", "restore__reset_Pin_title", fallback: "If you have forgotten the PIN or want to reset the 2FAS app, you have to reinstall it.")
    internal enum Reset {
      /// Restoring the app
      internal static let title = T.tr("Localizable", "restore__reset__title", fallback: "Restoring the app")
    }
  }
  internal enum Security {
    /// Change PIN
    internal static let changePin = T.tr("Localizable", "security__change_pin", fallback: "Change PIN")
    /// Please confirm your new PIN
    internal static let confirmNewPin = T.tr("Localizable", "security__confirm_new_pin", fallback: "Please confirm your new PIN")
    /// Please confirm you're the device owner
    internal static let confirmYouAreDeviceOwner = T.tr("Localizable", "security__confirm_you_are_device_owner", fallback: "Please confirm you're the device owner")
    /// Create PIN
    internal static let createPin = T.tr("Localizable", "security__create_pin", fallback: "Create PIN")
    /// Disable PIN
    internal static let disablePin = T.tr("Localizable", "security__disable_pin", fallback: "Disable PIN")
    /// Please enter your current PIN
    internal static let enterCurrentPin = T.tr("Localizable", "security__enter_current_pin", fallback: "Please enter your current PIN")
    /// Please enter your new PIN
    internal static let enterNewPin = T.tr("Localizable", "security__enter_new_pin", fallback: "Please enter your new PIN")
    /// Enter new PIN
    internal static let enterNewPinShort = T.tr("Localizable", "security__enter_new_pin_short", fallback: "Enter new PIN")
    /// Please enter your PIN
    internal static let enterPin = T.tr("Localizable", "security__enter_pin", fallback: "Please enter your PIN")
    /// Enter PIN
    internal static let enterPinShort = T.tr("Localizable", "security__enter_pin_short", fallback: "Enter PIN")
    /// Please enter your new %s PIN
    internal static func enterYourNewPin(_ p1: UnsafePointer<CChar>) -> String {
      return T.tr("Localizable", "security__enter_your_new_pin", p1, fallback: "Please enter your new %s PIN")
    }
    /// Incorrect PIN
    internal static let incorrectPIN = T.tr("Localizable", "security__incorrect_PIN", fallback: "Incorrect PIN")
    /// PIN incorrect! Please try again
    internal static let pinErrorIncorrect = T.tr("Localizable", "security__pin_error_incorrect", fallback: "PIN incorrect! Please try again")
    /// Repeat new PIN
    internal static let repeatNewPinShort = T.tr("Localizable", "security__repeat_new_pin_short", fallback: "Repeat new PIN")
    /// Too many attempts. Please try again later.
    internal static let tooManyAttemptsError = T.tr("Localizable", "security__too_many_attempts_error", fallback: "Too many attempts. Please try again later.")
    /// Too many attempts. Please try after one minute
    internal static let tooManyAttemptsError2 = T.tr("Localizable", "security__too_many_attempts_error_2", fallback: "Too many attempts. Please try after one minute")
    /// Too many attempts. Please try again after %@ minutes.
    internal static func tooManyAttemptsTryAgainAfter(_ p1: Any) -> String {
      return T.tr("Localizable", "security__too_many_attempts_try_again_after", String(describing: p1), fallback: "Too many attempts. Please try again after %@ minutes.")
    }
    /// Too many attempts. Please try again %@
    internal static func tooManyAttemptsTryAgainAfterFormatter(_ p1: Any) -> String {
      return T.tr("Localizable", "security__too_many_attempts_try_again_after_formatter", String(describing: p1), fallback: "Too many attempts. Please try again %@")
    }
  }
  internal enum Settings {
    /// 10 minutes
    internal static let _10Minutes = T.tr("Localizable", "settings__10_minutes", fallback: "10 minutes")
    /// 3 minutes
    internal static let _3Minutes = T.tr("Localizable", "settings__3_minutes", fallback: "3 minutes")
    /// 5 minutes
    internal static let _5Minutes = T.tr("Localizable", "settings__5_minutes", fallback: "5 minutes")
    /// About
    internal static let about = T.tr("Localizable", "settings__about", fallback: "About")
    /// Crash Reports
    internal static let aboutCrashOptoutTitle = T.tr("Localizable", "settings__about_crash_optout_title", fallback: "Crash Reports")
    /// App info, version and licenses.
    internal static let aboutDescription = T.tr("Localizable", "settings__about_description", fallback: "App info, version and licenses.")
    /// Acknowledgements
    internal static let acknowledgements = T.tr("Localizable", "settings__acknowledgements", fallback: "Acknowledgements")
    /// Advanced
    internal static let advanced = T.tr("Localizable", "settings__advanced", fallback: "Advanced")
    /// Lockout settings
    internal static let appBlocking = T.tr("Localizable", "settings__app_blocking", fallback: "Lockout settings")
    /// App security
    internal static let appSecurity = T.tr("Localizable", "settings__app_security", fallback: "App security")
    /// Appearance
    internal static let appearance = T.tr("Localizable", "settings__appearance", fallback: "Appearance")
    /// Tailor the app's appearance and features.
    internal static let appearanceDescription = T.tr("Localizable", "settings__appearance_description", fallback: "Tailor the app's appearance and features.")
    /// Apple Watch
    internal static let appleWatch = T.tr("Localizable", "settings__apple_watch", fallback: "Apple Watch")
    /// Backup and Synchronization
    internal static let backupAndSynchronization = T.tr("Localizable", "settings__backup_and_synchronization", fallback: "Backup and Synchronization")
    /// Backup and Transfer
    internal static let backupAndTransfer = T.tr("Localizable", "settings__backup_and_transfer", fallback: "Backup and Transfer")
    /// Back up and sync your Tokens across devices.
    internal static let backupDescription = T.tr("Localizable", "settings__backup_description", fallback: "Back up and sync your Tokens across devices.")
    /// Biometric Authentication
    internal static let biometricAuthentication = T.tr("Localizable", "settings__biometric_authentication", fallback: "Biometric Authentication")
    /// Biometrics
    internal static let biometrics = T.tr("Localizable", "settings__biometrics", fallback: "Biometrics")
    /// Lockout time
    internal static let blockFor = T.tr("Localizable", "settings__block_for", fallback: "Lockout time")
    /// Select the time for which the app will be locked.
    /// 
    internal static let blockForFooter = T.tr("Localizable", "settings__block_for_footer", fallback: "Select the time for which the app will be locked.\n")
    /// Browser Extension
    internal static let browserExtensionHeader = T.tr("Localizable", "settings__browser_extension_header", fallback: "Browser Extension")
    /// Pairing result
    internal static let browserExtensionResultToolbarTitle = T.tr("Localizable", "settings__browser_extension_result_toolbar_title", fallback: "Pairing result")
    /// Choose topic
    internal static let chooseTopic = T.tr("Localizable", "settings__choose_topic", fallback: "Choose topic")
    /// Configure mail service and try again
    internal static let configureMailServiceTryAgain = T.tr("Localizable", "settings__configure_mail_service_try_again", fallback: "Configure mail service and try again")
    /// Connected Extensions
    internal static let connectedExtensions = T.tr("Localizable", "settings__connected_extensions", fallback: "Connected Extensions")
    /// Manage connected browser extensions.
    internal static let connectedExtensionsDescription = T.tr("Localizable", "settings__connected_extensions_description", fallback: "Manage connected browser extensions.")
    /// Developer Options
    internal static let developer = T.tr("Localizable", "settings__developer", fallback: "Developer Options")
    /// Display selected services on widgets.
    internal static let displaySelectedServices = T.tr("Localizable", "settings__display_selected_services", fallback: "Display selected services on widgets.")
    /// Support the development of 2FAS.
    internal static let donateDescription = T.tr("Localizable", "settings__donate_description", fallback: "Support the development of 2FAS.")
    /// Donate to 2FAS
    internal static let donateTwofas = T.tr("Localizable", "settings__donate_twofas", fallback: "Donate to 2FAS")
    /// Donations
    internal static let donations = T.tr("Localizable", "settings__donations", fallback: "Donations")
    /// Send anonymous crash reports
    internal static let enableCrashlytics = T.tr("Localizable", "settings__enable_crashlytics", fallback: "Send anonymous crash reports")
    /// Send anonymous crash reports to help 2FAS identify and solve issues in the app (app restart required).
    internal static let enableCrashlyticsDescription = T.tr("Localizable", "settings__enable_crashlytics_description", fallback: "Send anonymous crash reports to help 2FAS identify and solve issues in the app (app restart required).")
    /// Export QR codes
    internal static let exportOptionsExportQrCodes = T.tr("Localizable", "settings__export_options_export_qr_codes", fallback: "Export QR codes")
    /// Choose how you would like to export your Tokens.
    internal static let exportOptionsFooter = T.tr("Localizable", "settings__export_options_footer", fallback: "Choose how you would like to export your Tokens.")
    /// Save OTPAuth file
    internal static let exportOptionsSaveFile = T.tr("Localizable", "settings__export_options_save_file", fallback: "Save OTPAuth file")
    /// Your Secret Keys are protected. Please add a PIN or Biometry lock to export them.
    internal static let exportPinNeeded = T.tr("Localizable", "settings__export_pin_needed", fallback: "Your Secret Keys are protected. Please add a PIN or Biometry lock to export them.")
    /// Export Options
    internal static let exportTitleOptions = T.tr("Localizable", "settings__export_title_options", fallback: "Export Options")
    /// Export QR codes
    internal static let exportTitleQrCodes = T.tr("Localizable", "settings__export_title_qr_codes", fallback: "Export QR codes")
    /// Export Tokens
    internal static let exportTitleTokens = T.tr("Localizable", "settings__export_title_tokens", fallback: "Export Tokens")
    /// Import Tokens
    internal static let externalImport = T.tr("Localizable", "settings__external_import", fallback: "Import Tokens")
    /// Face ID
    internal static let faceId = T.tr("Localizable", "settings__face_id", fallback: "Face ID")
    /// Are you sure? Without Google Drive sync, you won't be able to restore your Tokens if you lose or reset your phone!
    internal static let gdSyncDisableConfirm = T.tr("Localizable", "settings__gd_sync_disable_confirm", fallback: "Are you sure? Without Google Drive sync, you won't be able to restore your Tokens if you lose or reset your phone!")
    /// Google Drive sync reminder
    internal static let gdSyncInfo = T.tr("Localizable", "settings__gd_sync_info", fallback: "Google Drive sync reminder")
    /// General
    internal static let general = T.tr("Localizable", "settings__general", fallback: "General")
    /// Tokens will be revealed on tap.
    internal static let hideTokensDescription = T.tr("Localizable", "settings__hide_tokens_description", fallback: "Tokens will be revealed on tap.")
    /// Hide Tokens
    internal static let hideTokensTitle = T.tr("Localizable", "settings__hide_tokens_title", fallback: "Hide Tokens")
    /// Select the maximum number of unsuccessful attempts to enter the passcode before locking the application for a set amount of time.
    /// 
    internal static let howManyAttemptsFooter = T.tr("Localizable", "settings__how_many_attempts_footer", fallback: "Select the maximum number of unsuccessful attempts to enter the passcode before locking the application for a set amount of time.\n")
    /// Importing Tokens from text file
    internal static let importContentsFile = T.tr("Localizable", "settings__import_contents_file", fallback: "Importing Tokens from text file")
    /// Import from file
    internal static let importFromFile = T.tr("Localizable", "settings__import_from_file", fallback: "Import from file")
    /// Import Tokens from text file
    internal static let importFromTextFile = T.tr("Localizable", "settings__import_from_text_file", fallback: "Import Tokens from text file")
    /// Text file should contain a list of links starting with 'otpauth://'.
    internal static let importFromTextFileDescription = T.tr("Localizable", "settings__import_from_text_file_description", fallback: "Text file should contain a list of links starting with 'otpauth://'.")
    /// OTPAuth links
    internal static let importOtpauthTitle = T.tr("Localizable", "settings__import_otpauth_title", fallback: "OTPAuth links")
    /// Import Tokens from other apps.
    internal static let importTokensDescription = T.tr("Localizable", "settings__import_tokens_description", fallback: "Import Tokens from other apps.")
    /// Your support allows us to develop new features and improvements. Thank you!
    internal static let infoFooter = T.tr("Localizable", "settings__info_footer", fallback: "Your support allows us to develop new features and improvements. Thank you!")
    /// It matters
    internal static let itMatters = T.tr("Localizable", "settings__it_matters", fallback: "It matters")
    /// Knowledge
    internal static let knowledge = T.tr("Localizable", "settings__knowledge", fallback: "Knowledge")
    /// Max failed attempts
    internal static let limitOfTrials = T.tr("Localizable", "settings__limit_of_trials", fallback: "Max failed attempts")
    /// List style
    internal static let listStyle = T.tr("Localizable", "settings__list_style", fallback: "List style")
    /// Compact
    internal static let listStyleOptionCompact = T.tr("Localizable", "settings__list_style_option_compact", fallback: "Compact")
    /// Default
    internal static let listStyleOptionDefault = T.tr("Localizable", "settings__list_style_option_default", fallback: "Default")
    /// Large
    internal static let listStyleOptionLarge = T.tr("Localizable", "settings__list_style_option_large", fallback: "Large")
    /// Mail services are not available
    internal static let mailServicesNotAvailable = T.tr("Localizable", "settings__mail_services_not_available", fallback: "Mail services are not available")
    /// Manage Tokens
    internal static let manageTokens = T.tr("Localizable", "settings__manage_tokens", fallback: "Manage Tokens")
    /// More
    internal static let more = T.tr("Localizable", "settings__more", fallback: "More")
    /// No limit
    internal static let noLimit = T.tr("Localizable", "settings__no_limit", fallback: "No limit")
    /// Biometric Lock
    internal static let optionFingerprint = T.tr("Localizable", "settings__option_fingerprint", fallback: "Biometric Lock")
    /// To enable Biometric Lock, you need to enable and set a PIN Code.
    internal static let optionFingerprintDescription = T.tr("Localizable", "settings__option_fingerprint_description", fallback: "To enable Biometric Lock, you need to enable and set a PIN Code.")
    /// Allow screenshots
    internal static let optionScreenshots = T.tr("Localizable", "settings__option_screenshots", fallback: "Allow screenshots")
    /// Are you sure? This option allows you to take screenshots and record any screen within the app. However, this will also allow any external attempts to capture screens in the app.
    /// For safety reasons, this option will be automatically turned off after 30 minutes.
    internal static let optionScreenshotsConfirmDescription = T.tr("Localizable", "settings__option_screenshots_confirm_description", fallback: "Are you sure? This option allows you to take screenshots and record any screen within the app. However, this will also allow any external attempts to capture screens in the app.\nFor safety reasons, this option will be automatically turned off after 30 minutes.")
    /// Allow screenshots of the app?
    internal static let optionScreenshotsConfirmTitle = T.tr("Localizable", "settings__option_screenshots_confirm_title", fallback: "Allow screenshots of the app?")
    /// Allow screenshots of the app for 30 minutes.
    internal static let optionScreenshotsDescription = T.tr("Localizable", "settings__option_screenshots_description", fallback: "Allow screenshots of the app for 30 minutes.")
    /// Theme
    internal static let optionTheme = T.tr("Localizable", "settings__option_theme", fallback: "Theme")
    /// 4-digit code
    internal static let pin4Digits = T.tr("Localizable", "settings__pin_4_digits", fallback: "4-digit code")
    /// 6-digit code
    internal static let pin6Digits = T.tr("Localizable", "settings__pin_6_digits", fallback: "6-digit code")
    /// PIN code
    internal static let pinCode = T.tr("Localizable", "settings__pin_code", fallback: "PIN code")
    /// Preferences
    internal static let preferences = T.tr("Localizable", "settings__preferences", fallback: "Preferences")
    /// Privacy Policy
    internal static let privacyPolicy = T.tr("Localizable", "settings__privacy_policy", fallback: "Privacy Policy")
    /// Problem
    internal static let problem = T.tr("Localizable", "settings__problem", fallback: "Problem")
    /// Check out this awesome two-factor authentication app from 2FAS: https://2fas.com
    internal static let recommendation = T.tr("Localizable", "settings__recommendation ", fallback: "Check out this awesome two-factor authentication app from 2FAS: https://2fas.com")
    /// Removed Tokens
    internal static let removedItems = T.tr("Localizable", "settings__removed_items", fallback: "Removed Tokens")
    /// Recover or permanently delete Tokens you've removed from the app.
    internal static let removedItemsDescription = T.tr("Localizable", "settings__removed_items_description", fallback: "Recover or permanently delete Tokens you've removed from the app.")
    /// Restore
    internal static let restore = T.tr("Localizable", "settings__restore", fallback: "Restore")
    /// Security
    internal static let security = T.tr("Localizable", "settings__security", fallback: "Security")
    /// Control your app security and privacy settings.
    internal static let securityDescription = T.tr("Localizable", "settings__security_description", fallback: "Control your app security and privacy settings.")
    /// See incoming tokens on the list.
    internal static let seeIncomingTokens = T.tr("Localizable", "settings__see_incoming_tokens", fallback: "See incoming tokens on the list.")
    /// Select PIN length
    internal static let selectPinLength = T.tr("Localizable", "settings__select_pin_length", fallback: "Select PIN length")
    /// Send logs
    internal static let sendLogs = T.tr("Localizable", "settings__send_logs", fallback: "Send logs")
    /// Please enter or paste code provided by our support team
    internal static let sendLogsDescriptionEdit = T.tr("Localizable", "settings__send_logs_description_edit", fallback: "Please enter or paste code provided by our support team")
    /// Code provided by support team was autofilled. Send logs?
    internal static let sendLogsDescriptionLink = T.tr("Localizable", "settings__send_logs_description_link", fallback: "Code provided by support team was autofilled. Send logs?")
    /// Provided code has expired. Please contact support team to obtain a new one
    internal static let sendLogsErrorExpired = T.tr("Localizable", "settings__send_logs_error_expired", fallback: "Provided code has expired. Please contact support team to obtain a new one")
    /// There's no internet. Please check the connection and try again
    internal static let sendLogsErrorNoInternet = T.tr("Localizable", "settings__send_logs_error_no_internet", fallback: "There's no internet. Please check the connection and try again")
    /// Provided code is incorrect. Please double check it
    internal static let sendLogsErrorNotExists = T.tr("Localizable", "settings__send_logs_error_not_exists", fallback: "Provided code is incorrect. Please double check it")
    /// There seems to be a problem with our server. If it persists please contact our support team
    internal static let sendLogsErrorServer = T.tr("Localizable", "settings__send_logs_error_server", fallback: "There seems to be a problem with our server. If it persists please contact our support team")
    /// Operation failed
    internal static let sendLogsErrorTitle = T.tr("Localizable", "settings__send_logs_error_title", fallback: "Operation failed")
    /// Thanks for reaching out. We'll analyze them as soon as possible.
    internal static let sendLogsSentDescription = T.tr("Localizable", "settings__send_logs_sent_description", fallback: "Thanks for reaching out. We'll analyze them as soon as possible.")
    /// Logs sent
    internal static let sendLogsSentTitle = T.tr("Localizable", "settings__send_logs_sent_title", fallback: "Logs sent")
    /// Sending logs
    internal static let sendLogsTitle = T.tr("Localizable", "settings__send_logs_title", fallback: "Sending logs")
    /// Settings
    internal static let settings = T.tr("Localizable", "settings__settings", fallback: "Settings")
    /// Share the app
    internal static let shareApp = T.tr("Localizable", "settings__share_app", fallback: "Share the app")
    /// Show error details
    internal static let showErrorDetails = T.tr("Localizable", "settings__show_error_details", fallback: "Show error details")
    /// Show next Token
    internal static let showNextToken = T.tr("Localizable", "settings__show_next_token", fallback: "Show next Token")
    /// Show the next Token when the current one is about to expire.
    internal static let showNextTokenDesc = T.tr("Localizable", "settings__show_next_token_desc", fallback: "Show the next Token when the current one is about to expire.")
    /// Sort Tokens
    internal static let sortTokens = T.tr("Localizable", "settings__sort_tokens", fallback: "Sort Tokens")
    /// An SSL error has occurred and a secure connection to the server cannot be made. Ensure you have the latest version of the app or try to change the network.
    internal static let sslErrorDescription = T.tr("Localizable", "settings__ssl_error_description", fallback: "An SSL error has occurred and a secure connection to the server cannot be made. Ensure you have the latest version of the app or try to change the network.")
    /// SSL Error
    internal static let sslErrorTitle = T.tr("Localizable", "settings__ssl_error_title", fallback: "SSL Error")
    /// Suggestion
    internal static let suggestion = T.tr("Localizable", "settings__suggestion", fallback: "Suggestion")
    /// 2FAS Support
    internal static let support = T.tr("Localizable", "settings__support", fallback: "2FAS Support")
    /// Support and Share
    internal static let supportAndShare = T.tr("Localizable", "settings__support_and_share", fallback: "Support and Share")
    /// 2FAS Support
    internal static let supportDescription = T.tr("Localizable", "settings__support_description", fallback: "2FAS Support")
    /// Tell a friend
    internal static let tellAFriend = T.tr("Localizable", "settings__tell_a_friend", fallback: "Tell a friend")
    /// Terms of Service
    internal static let termsOfService = T.tr("Localizable", "settings__terms_of_service", fallback: "Terms of Service")
    /// Auto
    internal static let themeOptionAuto = T.tr("Localizable", "settings__theme_option_auto", fallback: "Auto")
    /// Auto - System Settings
    internal static let themeOptionAutoSystem = T.tr("Localizable", "settings__theme_option_auto_system", fallback: "Auto - System Settings")
    /// Dark
    internal static let themeOptionDark = T.tr("Localizable", "settings__theme_option_dark", fallback: "Dark")
    /// Light
    internal static let themeOptionLight = T.tr("Localizable", "settings__theme_option_light", fallback: "Light")
    /// Number of failed attempts:
    internal static let tooManyAttemptsHeader = T.tr("Localizable", "settings__too_many_attempts_header", fallback: "Number of failed attempts:")
    /// Touch ID
    internal static let touchId = T.tr("Localizable", "settings__touch_id", fallback: "Touch ID")
    /// Transfer tokens
    internal static let transfer = T.tr("Localizable", "settings__transfer", fallback: "Transfer tokens")
    /// Trash
    internal static let trash = T.tr("Localizable", "settings__trash", fallback: "Trash")
    /// Trash is Empty
    internal static let trashIsEmpty = T.tr("Localizable", "settings__trash_is_empty", fallback: "Trash is Empty")
    /// Retrieve from trash
    internal static let trashOption = T.tr("Localizable", "settings__trash_option", fallback: "Retrieve from trash")
    /// %d selected
    internal static func trashSelected(_ p1: Int) -> String {
      return T.tr("Localizable", "settings__trash_selected", p1, fallback: "%d selected")
    }
    /// Turn on the PIN code and Face ID authorization to prevent unauthorized access to your Tokens on this device.
    internal static let turnPinCodeToEnableFaceid = T.tr("Localizable", "settings__turn_pin_code_to_enable_faceid", fallback: "Turn on the PIN code and Face ID authorization to prevent unauthorized access to your Tokens on this device.")
    /// Turn on the PIN code and Touch ID authorization to prevent unauthorized access to your Tokens on this device.
    internal static let turnPinCodeToEnableTouchid = T.tr("Localizable", "settings__turn_pin_code_to_enable_touchid", fallback: "Turn on the PIN code and Touch ID authorization to prevent unauthorized access to your Tokens on this device.")
    /// App version %@
    internal static func version(_ p1: Any) -> String {
      return T.tr("Localizable", "settings__version", String(describing: p1), fallback: "App version %@")
    }
    /// Widgets
    internal static let widgets = T.tr("Localizable", "settings__widgets", fallback: "Widgets")
    /// After you enable widgets, all your Tokens can be accessed without your PIN code.
    /// 
    /// Are you sure you want to enable widgets?
    internal static let widgetsTitle = T.tr("Localizable", "settings__widgets_title", fallback: "After you enable widgets, all your Tokens can be accessed without your PIN code.\n\nAre you sure you want to enable widgets?")
    /// Write a review
    internal static let writeAReview = T.tr("Localizable", "settings__write_a_review", fallback: "Write a review")
  }
  internal enum Shortcuts {
    /// CAUTION! Risk of data loss!
    internal static let backupTitle = T.tr("Localizable", "shortcuts__backup_title", fallback: "CAUTION! Risk of data loss!")
    /// Pair service
    internal static let pairTitle = T.tr("Localizable", "shortcuts__pair_title", fallback: "Pair service")
    /// Search for service
    internal static let searchTitle = T.tr("Localizable", "shortcuts__search_title", fallback: "Search for service")
    /// Support
    internal static let supportTitle = T.tr("Localizable", "shortcuts__support_title", fallback: "Support")
  }
  internal enum Social {
    /// Discord
    internal static let discord = T.tr("Localizable", "social__discord", fallback: "Discord")
    /// Facebook
    internal static let facebook = T.tr("Localizable", "social__facebook", fallback: "Facebook")
    /// GitHub
    internal static let github = T.tr("Localizable", "social__github", fallback: "GitHub")
    /// LinkedIn
    internal static let linkedin = T.tr("Localizable", "social__linkedin", fallback: "LinkedIn")
    /// Reddit
    internal static let reddit = T.tr("Localizable", "social__reddit", fallback: "Reddit")
    /// Social media links
    internal static let socialMedia = T.tr("Localizable", "social__social_media", fallback: "Social media links")
    /// X (formerly Twitter)
    internal static let twitter = T.tr("Localizable", "social__twitter", fallback: "X (formerly Twitter)")
    /// YouTube
    internal static let youtube = T.tr("Localizable", "social__youtube", fallback: "YouTube")
  }
  internal enum Storage {
    /// If the key is still missing, the local data will be reset automatically. App launches left before that: %d
    internal static func keyLostAutoReset(_ p1: Int) -> String {
      return T.tr("Localizable", "storage__key_lost_auto_reset", p1, fallback: "If the key is still missing, the local data will be reset automatically. App launches left before that: %d")
    }
    /// 2FAS Auth can't find the key that protects the data stored on this device. The key never leaves the device it was created on, so this usually happens after restoring a backup or moving to a new device.
    /// 
    /// If this is the same device and nothing was restored, close 2FAS completely and open it again, or restart your device – nothing is removed for now.
    /// 
    /// If you know the key is gone, reset the local data. Services synced with iCloud will be downloaded again; other services have to be imported from your backup file.
    internal static let keyLostMsg = T.tr("Localizable", "storage__key_lost_msg", fallback: "2FAS Auth can't find the key that protects the data stored on this device. The key never leaves the device it was created on, so this usually happens after restoring a backup or moving to a new device.\n\nIf this is the same device and nothing was restored, close 2FAS completely and open it again, or restart your device – nothing is removed for now.\n\nIf you know the key is gone, reset the local data. Services synced with iCloud will be downloaded again; other services have to be imported from your backup file.")
    /// Your data can't be unlocked
    internal static let keyLostTitle = T.tr("Localizable", "storage__key_lost_title", fallback: "Your data can't be unlocked")
    /// 2FAS Auth can't access the key that protects your data right now, so your services can't be shown. Your data is safe and nothing was changed.
    /// 
    /// Try again in a moment. If that doesn't help, close 2FAS completely and open it again, or restart your device.
    /// 
    /// If that doesn't help, you can reset the local data. This removes the services stored on this device – services synced with iCloud will be downloaded again.
    internal static let localDataUnavailableMsg = T.tr("Localizable", "storage__local_data_unavailable_msg", fallback: "2FAS Auth can't access the key that protects your data right now, so your services can't be shown. Your data is safe and nothing was changed.\n\nTry again in a moment. If that doesn't help, close 2FAS completely and open it again, or restart your device.\n\nIf that doesn't help, you can reset the local data. This removes the services stored on this device – services synced with iCloud will be downloaded again.")
    /// Your data is temporarily unavailable
    internal static let localDataUnavailableTitle = T.tr("Localizable", "storage__local_data_unavailable_title", fallback: "Your data is temporarily unavailable")
    /// 2FAS Auth couldn't update the data stored on this device to the new format. Your data wasn't changed.
    /// 
    /// Try again. If it keeps failing, free up some storage space and restart your device.
    /// 
    /// As a last resort you can reset the local data. This removes the services stored on this device. Services synced with iCloud will be downloaded again.
    internal static let migrationFailedMsg = T.tr("Localizable", "storage__migration_failed_msg", fallback: "2FAS Auth couldn't update the data stored on this device to the new format. Your data wasn't changed.\n\nTry again. If it keeps failing, free up some storage space and restart your device.\n\nAs a last resort you can reset the local data. This removes the services stored on this device. Services synced with iCloud will be downloaded again.")
    /// Your data couldn't be updated
    internal static let migrationFailedTitle = T.tr("Localizable", "storage__migration_failed_title", fallback: "Your data couldn't be updated")
    /// Reset
    internal static let resetConfirmAction = T.tr("Localizable", "storage__reset_confirm_action", fallback: "Reset")
    /// All services stored on this device will be removed. This action cannot be undone. Services synced with iCloud will be downloaded again.
    internal static let resetConfirmMsg = T.tr("Localizable", "storage__reset_confirm_msg", fallback: "All services stored on this device will be removed. This action cannot be undone. Services synced with iCloud will be downloaded again.")
    /// Reset local data?
    internal static let resetConfirmTitle = T.tr("Localizable", "storage__reset_confirm_title", fallback: "Reset local data?")
    /// Reset local data
    internal static let resetLocalData = T.tr("Localizable", "storage__reset_local_data", fallback: "Reset local data")
    /// Still unavailable. Try again in a moment.
    internal static let stillUnavailable = T.tr("Localizable", "storage__still_unavailable", fallback: "Still unavailable. Try again in a moment.")
    /// Try again
    internal static let tryAgain = T.tr("Localizable", "storage__try_again", fallback: "Try again")
  }
  internal enum Tokens {
    /// Point your camera at the screen to scan the QR code.
    internal static let addDescription = T.tr("Localizable", "tokens__add_description", fallback: "Point your camera at the screen to scan the QR code.")
    /// Enter the Secret Key manually
    internal static let addEnterManual = T.tr("Localizable", "tokens__add_enter_manual", fallback: "Enter the Secret Key manually")
    /// Upload screenshot with QR code
    internal static let addFromGallery = T.tr("Localizable", "tokens__add_from_gallery", fallback: "Upload screenshot with QR code")
    /// Add group
    internal static let addGroup = T.tr("Localizable", "tokens__add_group", fallback: "Add group")
    /// Additional info
    internal static let addManualAdditionalInfo = T.tr("Localizable", "tokens__add_manual_additional_info", fallback: "Additional info")
    /// Advanced Token settings
    internal static let addManualAdvanced = T.tr("Localizable", "tokens__add_manual_advanced", fallback: "Advanced Token settings")
    /// Changing default Token settings is not recommended. Do so only when your 2FA provider requires it and when you have clear instructions.
    internal static let addManualAdvancedDescription = T.tr("Localizable", "tokens__add_manual_advanced_description", fallback: "Changing default Token settings is not recommended. Do so only when your 2FA provider requires it and when you have clear instructions.")
    /// is not recommended
    internal static let addManualAdvancedDescriptionHighlight = T.tr("Localizable", "tokens__add_manual_advanced_description_highlight", fallback: "is not recommended")
    /// Type in the service name and Secret Key
    internal static let addManualDescription = T.tr("Localizable", "tokens__add_manual_description", fallback: "Type in the service name and Secret Key")
    /// Add service
    internal static let addManualDoneCta = T.tr("Localizable", "tokens__add_manual_done_cta", fallback: "Add service")
    /// Don’t know what to do? Tap for help
    internal static let addManualHelpCta = T.tr("Localizable", "tokens__add_manual_help_cta", fallback: "Don’t know what to do? Tap for help")
    /// Other settings
    internal static let addManualOther = T.tr("Localizable", "tokens__add_manual_other", fallback: "Other settings")
    /// (optional)
    internal static let addManualOtherOptional = T.tr("Localizable", "tokens__add_manual_other_optional", fallback: "(optional)")
    /// Other optional settings
    internal static let addManualOtherSettings = T.tr("Localizable", "tokens__add_manual_other_settings", fallback: "Other optional settings")
    /// Secret Key
    internal static let addManualServiceKey = T.tr("Localizable", "tokens__add_manual_service_key", fallback: "Secret Key")
    /// Key
    internal static let addManualServiceKeyPlaceholder = T.tr("Localizable", "tokens__add_manual_service_key_placeholder", fallback: "Key")
    /// Service name
    internal static let addManualServiceName = T.tr("Localizable", "tokens__add_manual_service_name", fallback: "Service name")
    /// Name
    internal static let addManualServiceNamePlaceholder = T.tr("Localizable", "tokens__add_manual_service_name_placeholder", fallback: "Name")
    /// Pair the service with 2FAS
    internal static let addManualTitle = T.tr("Localizable", "tokens__add_manual_title", fallback: "Pair the service with 2FAS")
    /// Other methods
    internal static let addOtherMethods = T.tr("Localizable", "tokens__add_other_methods", fallback: "Other methods")
    /// Add new service
    internal static let addServiceTitle = T.tr("Localizable", "tokens__add_service_title", fallback: "Add new service")
    /// Enter this Token on the service’s website to finish pairing.
    internal static let addSuccessDescription = T.tr("Localizable", "tokens__add_success_description", fallback: "Enter this Token on the service’s website to finish pairing.")
    /// Almost done!
    internal static let addSuccessTitle = T.tr("Localizable", "tokens__add_success_title", fallback: "Almost done!")
    /// Pair the service with 2FAS
    internal static let addTitle = T.tr("Localizable", "tokens__add_title", fallback: "Pair the service with 2FAS")
    /// Guide me
    internal static let addWithGuide = T.tr("Localizable", "tokens__add_with_guide", fallback: "Guide me")
    /// What service do you want to add?
    internal static let addingServiceQuestionTitle = T.tr("Localizable", "tokens__adding_service_question_title", fallback: "What service do you want to add?")
    /// Additional info
    internal static let additionalInfo = T.tr("Localizable", "tokens__additional_info", fallback: "Additional info")
    /// Advanced
    internal static let advanced = T.tr("Localizable", "tokens__advanced", fallback: "Advanced")
    /// Alert
    internal static let advancedAlert = T.tr("Localizable", "tokens__advanced_alert", fallback: "Alert")
    /// Changing advanced settings is not recommended. Do so only when your 2FA provider requires it and when you have clear instructions.
    internal static let advancedAlertDescriptionTitle = T.tr("Localizable", "tokens__advanced_alert_description_title", fallback: "Changing advanced settings is not recommended. Do so only when your 2FA provider requires it and when you have clear instructions.")
    /// Changing advanced settings is not recommended. Do so only when your 2FA provider requires it and when you have clear instructions.
    internal static let advancedSettingsFooterTitle = T.tr("Localizable", "tokens__advanced_settings_footer_title", fallback: "Changing advanced settings is not recommended. Do so only when your 2FA provider requires it and when you have clear instructions.")
    /// Algorithm
    internal static let algorithm = T.tr("Localizable", "tokens__algorithm", fallback: "Algorithm")
    /// All tokens will be moved to the group: "My tokens"
    internal static let allTokensMovedToGroupTitle = T.tr("Localizable", "tokens__all_tokens_moved_to_group_title", fallback: "All tokens will be moved to the group: \"My tokens\"")
    /// Badge color
    internal static let badgeColor = T.tr("Localizable", "tokens__badge_color", fallback: "Badge color")
    /// Brand icon
    internal static let brandIcon = T.tr("Localizable", "tokens__brand_icon", fallback: "Brand icon")
    /// Camera is unavailable
    internal static let cameraIsUnavailable = T.tr("Localizable", "tokens__camera_is_unavailable", fallback: "Camera is unavailable")
    /// Camera is unavailable. Check app's access permission in System Settings
    internal static let cameraIsUnavailableAppPermission = T.tr("Localizable", "tokens__camera_is_unavailable_app_permission", fallback: "Camera is unavailable. Check app's access permission in System Settings")
    /// System Settings
    internal static let cameraIsUnavailableAppPermissionUnderline = T.tr("Localizable", "tokens__camera_is_unavailable_app_permission_underline", fallback: "System Settings")
    /// CAUTION
    internal static let caution = T.tr("Localizable", "tokens__caution", fallback: "CAUTION")
    /// Change brand icon
    internal static let changeBrandIcon = T.tr("Localizable", "tokens__change_brand_icon", fallback: "Change brand icon")
    /// Change icon
    internal static let changeIcon = T.tr("Localizable", "tokens__change_icon", fallback: "Change icon")
    /// Change label
    internal static let changeLabel = T.tr("Localizable", "tokens__change_label", fallback: "Change label")
    /// Check if the app has proper permissions in the System Settings
    internal static let checkAppPermissions = T.tr("Localizable", "tokens__check_app_permissions", fallback: "Check if the app has proper permissions in the System Settings")
    /// Choose method
    internal static let chooseMethod = T.tr("Localizable", "tokens__choose_method", fallback: "Choose method")
    /// Token copied to clipboard!
    internal static let copiedClipboard = T.tr("Localizable", "tokens__copied_clipboard", fallback: "Token copied to clipboard!")
    /// Copy OTP Auth link
    internal static let copyLink = T.tr("Localizable", "tokens__copy_link", fallback: "Copy OTP Auth link")
    /// Copy Secret Key
    internal static let copySecret = T.tr("Localizable", "tokens__copy_secret", fallback: "Copy Secret Key")
    /// Copy
    internal static let copyToken = T.tr("Localizable", "tokens__copy_token", fallback: "Copy")
    /// Copy Token
    internal static let copyTokenLong = T.tr("Localizable", "tokens__copy_token_long", fallback: "Copy Token")
    /// Copy URI
    internal static let copyUri = T.tr("Localizable", "tokens__copy_uri", fallback: "Copy URI")
    /// Counter
    internal static let counter = T.tr("Localizable", "tokens__counter", fallback: "Counter")
    /// Customize service
    internal static let customizeServiceTitle = T.tr("Localizable", "tokens__customize_service_title", fallback: "Customize service")
    /// Are you sure you want to delete %d selected services?
    internal static func deleteSelectedMsg(_ p1: Int) -> String {
      return T.tr("Localizable", "tokens__delete_selected_msg", p1, fallback: "Are you sure you want to delete %d selected services?")
    }
    /// Are you sure you want to delete this service?
    internal static let deleteServiceMsg = T.tr("Localizable", "tokens__delete_service_msg", fallback: "Are you sure you want to delete this service?")
    /// Are you sure you want to delete the Token for:
    internal static let deleteToken = T.tr("Localizable", "tokens__delete_token", fallback: "Are you sure you want to delete the Token for:")
    /// Do you want to permanently delete this 2FA service?
    internal static let doYouReallyWantToRemoveAllDevices = T.tr("Localizable", "tokens__do_you_really_want_to_remove_all_devices", fallback: "Do you want to permanently delete this 2FA service?")
    /// Duplicated Secret Key
    internal static let duplicatedPrivateKey = T.tr("Localizable", "tokens__duplicated_private_key", fallback: "Duplicated Secret Key")
    /// Edit icon
    internal static let editIcon = T.tr("Localizable", "tokens__edit_icon", fallback: "Edit icon")
    /// Add first service
    internal static let emptyListTitle = T.tr("Localizable", "tokens__empty_list_title", fallback: "Add first service")
    /// You have **%d** services in your Trash.
    internal static func emptyScreenInTrash(_ p1: Int) -> String {
      return T.tr("Localizable", "tokens__empty_screen_in_trash", p1, fallback: "You have **%d** services in your Trash.")
    }
    /// Looking for your services?
    internal static let emptyScreenTrashedTitle = T.tr("Localizable", "tokens__empty_screen_trashed_title", fallback: "Looking for your services?")
    /// Enter Service Name
    internal static let enterServiceName = T.tr("Localizable", "tokens__enter_service_name", fallback: "Enter Service Name")
    /// Add manually
    internal static let fabAddmanually = T.tr("Localizable", "tokens__fab_addmanually", fallback: "Add manually")
    /// Favorite Services
    internal static let favoriteServices = T.tr("Localizable", "tokens__favorite_services", fallback: "Favorite Services")
    /// Service added successfully. We strongly recommend that you 
    internal static let galleryAdviceContentFirst = T.tr("Localizable", "tokens__gallery_advice_content_first", fallback: "Service added successfully. We strongly recommend that you ")
    /// 
    /// If someone takes over this QR code screenshot, they will be able to get your 2FA codes to this service.
    internal static let galleryAdviceContentLast = T.tr("Localizable", "tokens__gallery_advice_content_last", fallback: "\nIf someone takes over this QR code screenshot, they will be able to get your 2FA codes to this service.")
    /// delete the QR screenshot from your gallery.
    internal static let galleryAdviceContentMiddleBold = T.tr("Localizable", "tokens__gallery_advice_content_middle_bold", fallback: "delete the QR screenshot from your gallery.")
    /// Best practice
    internal static let galleryAdviceTitle = T.tr("Localizable", "tokens__gallery_advice_title", fallback: "Best practice")
    /// Importing 2FA Tokens from the Google Authenticator app
    internal static let googleAuthImport = T.tr("Localizable", "tokens__google_auth_import", fallback: "Importing 2FA Tokens from the Google Authenticator app")
    /// This QR code allows you to import Tokens from Google Authenticator
    internal static let googleAuthImportSubtitle = T.tr("Localizable", "tokens__google_auth_import_subtitle", fallback: "This QR code allows you to import Tokens from Google Authenticator")
    /// Importing Tokens
    internal static let googleAuthImportSubtitleEnd = T.tr("Localizable", "tokens__google_auth_import_subtitle_end", fallback: "Importing Tokens")
    /// %d out of %d
    internal static func googleAuthOutOfTitle(_ p1: Int, _ p2: Int) -> String {
      return T.tr("Localizable", "tokens__google_auth_out_of_title", p1, p2, fallback: "%d out of %d")
    }
    /// You have already scanned this QR code.
    internal static let googleImportAlreadyScannedMessage = T.tr("Localizable", "tokens__google_import_already_scanned_message", fallback: "You have already scanned this QR code.")
    /// Already scanned
    internal static let googleImportAlreadyScannedTitle = T.tr("Localizable", "tokens__google_import_already_scanned_title", fallback: "Already scanned")
    /// This QR code comes from a different Google Authenticator export. Scan all codes from a single export.
    internal static let googleImportDifferentBatchMessage = T.tr("Localizable", "tokens__google_import_different_batch_message", fallback: "This QR code comes from a different Google Authenticator export. Scan all codes from a single export.")
    /// Different export
    internal static let googleImportDifferentBatchTitle = T.tr("Localizable", "tokens__google_import_different_batch_title", fallback: "Different export")
    /// This is part of a multiple QR code export
    internal static let googleImportMultiSubtitle = T.tr("Localizable", "tokens__google_import_multi_subtitle", fallback: "This is part of a multiple QR code export")
    /// Import only scanned codes
    internal static let googleImportOnlyScanned = T.tr("Localizable", "tokens__google_import_only_scanned", fallback: "Import only scanned codes")
    /// Scanned %d of %d QR codes
    internal static func googleImportScannedCount(_ p1: Int, _ p2: Int) -> String {
      return T.tr("Localizable", "tokens__google_import_scanned_count", p1, p2, fallback: "Scanned %d of %d QR codes")
    }
    /// Google Authenticator import
    internal static let googleImportTitle = T.tr("Localizable", "tokens__google_import_title", fallback: "Google Authenticator import")
    /// Group
    internal static let group = T.tr("Localizable", "tokens__group", fallback: "Group")
    /// Group name:
    internal static let groupName = T.tr("Localizable", "tokens__group_name", fallback: "Group name:")
    /// Use default
    internal static let groupUseDefaultName = T.tr("Localizable", "tokens__group_use_default_name", fallback: "Use default")
    /// HOTP
    internal static let hotp = T.tr("Localizable", "tokens__hotp", fallback: "HOTP")
    /// HOTP services aren't supported yet
    internal static let hotpNotSupported = T.tr("Localizable", "tokens__hotp_not_supported", fallback: "HOTP services aren't supported yet")
    /// Yes, I want to delete this service
    internal static let iWantToDeleteThisToken = T.tr("Localizable", "tokens__i_want_to_delete_this_token", fallback: "Yes, I want to delete this service")
    /// Icon
    internal static let iconEditorIcon = T.tr("Localizable", "tokens__icon_editor_icon", fallback: "Icon")
    /// 1 or 2 characters
    internal static let iconEditorLabelPlaceholder = T.tr("Localizable", "tokens__icon_editor_label_placeholder", fallback: "1 or 2 characters")
    /// Search services
    internal static let iconEditorSearch = T.tr("Localizable", "tokens__icon_editor_search", fallback: "Search services")
    /// Incorrect Secret Key (only numbers 2 to 7, letters), max. 512 chars long
    internal static let incorrectServiceKey = T.tr("Localizable", "tokens__incorrect_service_key", fallback: "Incorrect Secret Key (only numbers 2 to 7, letters), max. 512 chars long")
    /// Initial counter
    internal static let initialCounter = T.tr("Localizable", "tokens__initial_counter", fallback: "Initial counter")
    /// Label
    internal static let label = T.tr("Localizable", "tokens__label", fallback: "Label")
    /// Label (1 or 2 characters):
    internal static let labelCharactersTitle = T.tr("Localizable", "tokens__label_characters_title", fallback: "Label (1 or 2 characters):")
    /// Importing 2FA Tokens from the LastPass app
    internal static let lastPassImport = T.tr("Localizable", "tokens__last_pass_import", fallback: "Importing 2FA Tokens from the LastPass app")
    /// This QR code allows you to import Tokens from LastPass
    internal static let lastPassImportSubtitle = T.tr("Localizable", "tokens__last_pass_import_subtitle", fallback: "This QR code allows you to import Tokens from LastPass")
    /// Manage list
    internal static let manageList = T.tr("Localizable", "tokens__manage_list", fallback: "Manage list")
    /// Move down
    internal static let moveDown = T.tr("Localizable", "tokens__move_down", fallback: "Move down")
    /// Move to Trash
    internal static let moveToTrash = T.tr("Localizable", "tokens__move_to_trash", fallback: "Move to Trash")
    /// Move up
    internal static let moveUp = T.tr("Localizable", "tokens__move_up", fallback: "Move up")
    /// My Tokens
    internal static let myTokens = T.tr("Localizable", "tokens__my_tokens", fallback: "My Tokens")
    /// Next Token copied to clipboard!
    internal static let nextCopiedClipboard = T.tr("Localizable", "tokens__next_copied_clipboard", fallback: "Next Token copied to clipboard!")
    /// Next Token: %@
    internal static func nextToken(_ p1: Any) -> String {
      return T.tr("Localizable", "tokens__next_token", String(describing: p1), fallback: "Next Token: %@")
    }
    /// Next Token value
    internal static let nextTokenTitle = T.tr("Localizable", "tokens__next_token_title", fallback: "Next Token value")
    /// There is no correct QR code in the selected image. Please try a different image.
    internal static let noCorrectQrCodeFoundTitle = T.tr("Localizable", "tokens__no_correct_qr_code_found_title", fallback: "There is no correct QR code in the selected image. Please try a different image.")
    /// No QR codes found
    internal static let noQrCodesFound = T.tr("Localizable", "tokens__no_qr_codes_found", fallback: "No QR codes found")
    /// %@ added
    internal static func numAdded(_ p1: Any) -> String {
      return T.tr("Localizable", "tokens__num_added", String(describing: p1), fallback: "%@ added")
    }
    /// Number of digits
    internal static let numberOfDigits = T.tr("Localizable", "tokens__number_of_digits", fallback: "Number of digits")
    /// Can’t find a brand icon in the 2FAS app?
    internal static let orderIconDescription = T.tr("Localizable", "tokens__order_icon_description", fallback: "Can’t find a brand icon in the 2FAS app?")
    /// Request a brand icon
    internal static let orderIconLink = T.tr("Localizable", "tokens__order_icon_link", fallback: "Request a brand icon")
    /// Request a brand icon
    internal static let orderIconTitle = T.tr("Localizable", "tokens__order_icon_title", fallback: "Request a brand icon")
    /// Submit icon as a company
    internal static let orderMenuOptionCompany = T.tr("Localizable", "tokens__order_menu_option_company", fallback: "Submit icon as a company")
    /// Request icon as a user
    internal static let orderMenuOptionUser = T.tr("Localizable", "tokens__order_menu_option_user", fallback: "Request icon as a user")
    /// Select the request method
    internal static let orderMenuTitle = T.tr("Localizable", "tokens__order_menu_title", fallback: "Select the request method")
    /// Other methods?
    internal static let otherMethodsHeader = T.tr("Localizable", "tokens__other_methods_header", fallback: "Other methods?")
    /// OTP Authentication
    internal static let otpAuthentication = T.tr("Localizable", "tokens__otp_authentication", fallback: "OTP Authentication")
    /// Personalization
    internal static let personalization = T.tr("Localizable", "tokens__personalization", fallback: "Personalization")
    /// Background color:
    internal static let pickBackgroundColor = T.tr("Localizable", "tokens__pick_background_color", fallback: "Background color:")
    /// This QR code takes you to the App Store
    internal static let qrCodeLeadsToAppStore = T.tr("Localizable", "tokens__qr_code_leads_to_app_store", fallback: "This QR code takes you to the App Store")
    /// This QR code takes you to the Google Store
    internal static let qrCodeLeadsToGoogleStore = T.tr("Localizable", "tokens__qr_code_leads_to_google_store", fallback: "This QR code takes you to the Google Store")
    /// Share service QR code
    internal static let qrCodeShare = T.tr("Localizable", "tokens__qr_code_share", fallback: "Share service QR code")
    /// Show service QR code
    internal static let qrCodeShow = T.tr("Localizable", "tokens__qr_code_show", fallback: "Show service QR code")
    /// This QR code does not work!
    internal static let qrDoesNotWork = T.tr("Localizable", "tokens__qr_does_not_work", fallback: "This QR code does not work!")
    /// Point your camera to the right QR code and scan again.
    internal static let qrPointAndScanAgain = T.tr("Localizable", "tokens__qr_point_and_scan_again", fallback: "Point your camera to the right QR code and scan again.")
    /// Could not read the QR code from the image!
    internal static let qrReadImageFailed = T.tr("Localizable", "tokens__qr_read_image_failed", fallback: "Could not read the QR code from the image!")
    /// Try to select a different image.
    internal static let qrReadImageTryAgain = T.tr("Localizable", "tokens__qr_read_image_try_again", fallback: "Try to select a different image.")
    /// Refresh time
    internal static let refreshTime = T.tr("Localizable", "tokens__refresh_time", fallback: "Refresh time")
    /// Delete Token
    internal static let removeForever = T.tr("Localizable", "tokens__remove_forever", fallback: "Delete Token")
    /// Delete
    internal static let removeItForever = T.tr("Localizable", "tokens__remove_it_forever", fallback: "Delete")
    /// Remove this service from 2FAS app
    internal static let removeServiceFromApp = T.tr("Localizable", "tokens__remove_service_from_app", fallback: "Remove this service from 2FAS app")
    /// Removing Group
    internal static let removingGroup = T.tr("Localizable", "tokens__removing_group", fallback: "Removing Group")
    /// or
    internal static let requestIconMiddle = T.tr("Localizable", "tokens__request_icon_middle", fallback: "or")
    /// Request an icon
    internal static let requestIconPageTitle = T.tr("Localizable", "tokens__request_icon_page_title", fallback: "Request an icon")
    /// You can use Social Media or email and share this text with them:
    internal static let requestIconProviderDescription = T.tr("Localizable", "tokens__request_icon_provider_description", fallback: "You can use Social Media or email and share this text with them:")
    /// Don’t forget to tag the company’s official account!
    internal static let requestIconProviderFootnote = T.tr("Localizable", "tokens__request_icon_provider_footnote", fallback: "Don’t forget to tag the company’s official account!")
    /// Hey! I’m using the 2FAS app to log in to your service with 2FA. However, your icon is missing! You can submit your icon here: https://2fas.com/yb
    internal static let requestIconProviderMessage = T.tr("Localizable", "tokens__request_icon_provider_message", fallback: "Hey! I’m using the 2FAS app to log in to your service with 2FA. However, your icon is missing! You can submit your icon here: https://2fas.com/yb")
    /// https://2fas.com/yb
    internal static let requestIconProviderMessageLink = T.tr("Localizable", "tokens__request_icon_provider_message_link", fallback: "https://2fas.com/yb")
    /// Let the service provider know
    internal static let requestIconProviderTitle = T.tr("Localizable", "tokens__request_icon_provider_title", fallback: "Let the service provider know")
    /// and let users vote for requested icons.
    internal static let requestIconSocialDescription = T.tr("Localizable", "tokens__request_icon_social_description", fallback: "and let users vote for requested icons.")
    /// Log in to our Discord server
    internal static let requestIconSocialLink = T.tr("Localizable", "tokens__request_icon_social_link", fallback: "Log in to our Discord server")
    /// Let us know on Discord
    internal static let requestIconSocialTitle = T.tr("Localizable", "tokens__request_icon_social_title", fallback: "Let us know on Discord")
    /// Retype this Token
    internal static let retypeThisToken = T.tr("Localizable", "tokens__retype_this_token", fallback: "Retype this Token")
    /// Point your camera to the screen to scan the QR code
    internal static let scanQrCodeTitle = T.tr("Localizable", "tokens__scan_qr_code_title", fallback: "Point your camera to the screen to scan the QR code")
    /// Search
    internal static let searchServiceTitle = T.tr("Localizable", "tokens__search_service_title", fallback: "Search")
    /// %d sec
    internal static func second(_ p1: Int) -> String {
      return T.tr("Localizable", "tokens__second", p1, fallback: "%d sec")
    }
    /// Select from Gallery
    internal static let selectFromGallery = T.tr("Localizable", "tokens__select_from_gallery", fallback: "Select from Gallery")
    /// Select group
    internal static let selectGroup = T.tr("Localizable", "tokens__select_group", fallback: "Select group")
    /// Select Service
    internal static let selectService = T.tr("Localizable", "tokens__select_service", fallback: "Select Service")
    /// Service could not be added because Secret Key is invalid. Try again.
    internal static let serviceAddError = T.tr("Localizable", "tokens__service_add_error", fallback: "Service could not be added because Secret Key is invalid. Try again.")
    /// Service with this Secret Key already exists. Do you want to override it?
    internal static let serviceAlreadyExists = T.tr("Localizable", "tokens__service_already_exists", fallback: "Service with this Secret Key already exists. Do you want to override it?")
    /// Possible service type: %@
    internal static func serviceAutodetectedTitle(_ p1: Any) -> String {
      return T.tr("Localizable", "tokens__service_autodetected_title", String(describing: p1), fallback: "Possible service type: %@")
    }
    /// Service Information
    internal static let serviceInformation = T.tr("Localizable", "tokens__service_information", fallback: "Service Information")
    /// Secret Key
    internal static let serviceKey = T.tr("Localizable", "tokens__service_key", fallback: "Secret Key")
    /// Secret Key from scanned code is already used in %@. You're probably scanning it again
    internal static func serviceKeyAlreadyUsedTitle(_ p1: Any) -> String {
      return T.tr("Localizable", "tokens__service_key_already_used_title", String(describing: p1), fallback: "Secret Key from scanned code is already used in %@. You're probably scanning it again")
    }
    /// Key contains invalid characters
    internal static let serviceKeyInvalidCharacters = T.tr("Localizable", "tokens__service_key_invalid_characters", fallback: "Key contains invalid characters")
    /// Secret Key has an invalid format
    internal static let serviceKeyInvalidFormat = T.tr("Localizable", "tokens__service_key_invalid_format", fallback: "Secret Key has an invalid format")
    /// Secret Key is too short. Minimum 4 characters
    internal static let serviceKeyToShort = T.tr("Localizable", "tokens__service_key_to_short", fallback: "Secret Key is too short. Minimum 4 characters")
    /// Service Name
    internal static let serviceName = T.tr("Localizable", "tokens__service_name", fallback: "Service Name")
    /// Provided name is too long (max %d chars)
    internal static func serviceNameTooLong(_ p1: Int) -> String {
      return T.tr("Localizable", "tokens__service_name_too_long", p1, fallback: "Provided name is too long (max %d chars)")
    }
    /// Provided name is too short (min. %d chars)
    internal static func serviceNameTooShort(_ p1: Int) -> String {
      return T.tr("Localizable", "tokens__service_name_too_short", p1, fallback: "Provided name is too short (min. %d chars)")
    }
    /// Unfortunately, we don't know that service. How would you like to name it?
    internal static let serviceNameUnknownTitle = T.tr("Localizable", "tokens__service_name_unknown_title", fallback: "Unfortunately, we don't know that service. How would you like to name it?")
    /// Sorry, service not found
    internal static let serviceNotFoundSearch = T.tr("Localizable", "tokens__service_not_found_search", fallback: "Sorry, service not found")
    /// Do you want to discard your changes?
    internal static let serviceUnsavedChanges = T.tr("Localizable", "tokens__service_unsaved_changes", fallback: "Do you want to discard your changes?")
    /// Unsaved changes
    internal static let serviceUnsavedChangesTitle = T.tr("Localizable", "tokens__service_unsaved_changes_title", fallback: "Unsaved changes")
    /// Service QR code
    internal static let showQrCode = T.tr("Localizable", "tokens__show_qr_code", fallback: "Service QR code")
    /// Show Secret Key
    internal static let showServiceKey = T.tr("Localizable", "tokens__show_service_key", fallback: "Show Secret Key")
    /// Your Secret Key is protected. Please add a PIN or Biometry lock to see it.
    internal static let showServiceKeySetupLock = T.tr("Localizable", "tokens__show_service_key_setup_lock", fallback: "Your Secret Key is protected. Please add a PIN or Biometry lock to see it.")
    /// Your service is protected. Please add a PIN or Fingerprint lock to see QR code.
    internal static let showServiceQrSetupLock = T.tr("Localizable", "tokens__show_service_qr_setup_lock", fallback: "Your service is protected. Please add a PIN or Fingerprint lock to see QR code.")
    /// You will not be able to sign in to your %@ account without this Token, as long as you have second factor authentication for %@ turned on.
    internal static func signInNotPossibleTitle(_ p1: Any, _ p2: Any) -> String {
      return T.tr("Localizable", "tokens__sign_in_not_possible_title", String(describing: p1), String(describing: p2), fallback: "You will not be able to sign in to your %@ account without this Token, as long as you have second factor authentication for %@ turned on.")
    }
    /// Sort
    internal static let sortBy = T.tr("Localizable", "tokens__sort_by", fallback: "Sort")
    /// A - Z
    internal static let sortByAToZ = T.tr("Localizable", "tokens__sort_by_a_to_z", fallback: "A - Z")
    /// Manual
    internal static let sortByManual = T.tr("Localizable", "tokens__sort_by_manual", fallback: "Manual")
    /// Z - A
    internal static let sortByZToA = T.tr("Localizable", "tokens__sort_by_z_to_a", fallback: "Z - A")
    /// STEAM
    internal static let steam = T.tr("Localizable", "tokens__steam", fallback: "STEAM")
    /// This QR code is incorrect or not supported. Try again.
    internal static let thisQrCodeIsInavlid = T.tr("Localizable", "tokens__this_qr_code_is_inavlid", fallback: "This QR code is incorrect or not supported. Try again.")
    /// You won't be able to restore this Token anymore.
    internal static let tokenNotPossibleToRestore = T.tr("Localizable", "tokens__token_not_possible_to_restore", fallback: "You won't be able to restore this Token anymore.")
    /// Token settings
    internal static let tokenSettings = T.tr("Localizable", "tokens__token_settings", fallback: "Token settings")
    /// Services list is empty
    internal static let tokensListIsEmpty = T.tr("Localizable", "tokens__tokens_list_is_empty", fallback: "Services list is empty")
    /// TOTP
    internal static let totp = T.tr("Localizable", "tokens__totp", fallback: "TOTP")
    /// OK, let's try again
    internal static let tryAgain = T.tr("Localizable", "tokens__try_again", fallback: "OK, let's try again")
    /// Take another try with a different search term
    internal static let tryDifferentSearchTerm = T.tr("Localizable", "tokens__try_different_search_term", fallback: "Take another try with a different search term")
    /// Type Service Name
    internal static let typeServiceName = T.tr("Localizable", "tokens__type_service_name", fallback: "Type Service Name")
    /// Unlock and retype this Token
    internal static let unlockAndRetypeTokenTitle = T.tr("Localizable", "tokens__unlock_and_retype_token_title", fallback: "Unlock and retype this Token")
    /// Use the "+" button to add a new service
    internal static let usePlusButtonToAddTokens = T.tr("Localizable", "tokens__use_plus_button_to_add_tokens", fallback: "Use the \"+\" button to add a new service")
    /// You will be unable to sign in to your %@ account without this Token as long as you have two-factor authentication for %@ enabled.
    /// 
    /// You will be unable to restore this Token from 2FAS trash.
    internal static func youWillNotBeAbleToSignInToYour(_ p1: Any, _ p2: Any) -> String {
      return T.tr("Localizable", "tokens__you_will_not_be_able_to_sign_in_to_your", String(describing: p1), String(describing: p2), fallback: "You will be unable to sign in to your %@ account without this Token as long as you have two-factor authentication for %@ enabled.\n\nYou will be unable to restore this Token from 2FAS trash.")
    }
  }
  internal enum Transfer {
    /// Export Tokens to file
    internal static let exportOtpFile = T.tr("Localizable", "transfer__export_otp_file", fallback: "Export Tokens to file")
    /// Export Tokens as QR codes
    internal static let exportOtpQr = T.tr("Localizable", "transfer__export_otp_qr", fallback: "Export Tokens as QR codes")
    /// Export to OTPAuth
    internal static let exportSectionTitle = T.tr("Localizable", "transfer__export_section_title", fallback: "Export to OTPAuth")
    /// General OTPAuth file
    internal static let importOtpauthFile = T.tr("Localizable", "transfer__import_otpauth_file", fallback: "General OTPAuth file")
    /// Import from other apps
    internal static let importSectionTitle = T.tr("Localizable", "transfer__import_section_title", fallback: "Import from other apps")
  }
  internal enum Voiceover {
    /// Add Group
    internal static let addGroup = T.tr("Localizable", "voiceover__add_group", fallback: "Add Group")
    /// Add Service
    internal static let addService = T.tr("Localizable", "voiceover__add_service", fallback: "Add Service")
    /// Additional info: %@
    internal static func additionalInfo(_ p1: Any) -> String {
      return T.tr("Localizable", "voiceover__additional_info", String(describing: p1), fallback: "Additional info: %@")
    }
    /// Badge color: %@
    internal static func badgeColor(_ p1: Any) -> String {
      return T.tr("Localizable", "voiceover__badge_color", String(describing: p1), fallback: "Badge color: %@")
    }
    /// Copy Secret Key
    internal static let copyServiceKey = T.tr("Localizable", "voiceover__copy_service_key", fallback: "Copy Secret Key")
    /// Delete button
    internal static let deleteButton = T.tr("Localizable", "voiceover__delete_button", fallback: "Delete button")
    /// Dismissing
    internal static let dismissing = T.tr("Localizable", "voiceover__dismissing", fallback: "Dismissing")
    /// Edit %@
    internal static func edit(_ p1: Any) -> String {
      return T.tr("Localizable", "voiceover__edit", String(describing: p1), fallback: "Edit %@")
    }
    /// No search results
    internal static let noSearchResults = T.tr("Localizable", "voiceover__no_search_results", fallback: "No search results")
    /// Not selected
    internal static let notSelected = T.tr("Localizable", "voiceover__not_selected", fallback: "Not selected")
    /// This field contains a hidden Secret Key. To reveal it, use the Show button. It will only work if you have set up the app's PIN for the lock screen
    internal static let revealHiddenSecretKeyButtonTitle = T.tr("Localizable", "voiceover__reveal_hidden_secret_key_button_title", fallback: "This field contains a hidden Secret Key. To reveal it, use the Show button. It will only work if you have set up the app's PIN for the lock screen")
    /// Token time left
    internal static let secondsLeftCounterTitle = T.tr("Localizable", "voiceover__seconds_left_counter_title", fallback: "Token time left")
    /// Only numbers 2 to 9, letters. At least 4 characters
    internal static let secretHint = T.tr("Localizable", "voiceover__secret_hint", fallback: "Only numbers 2 to 9, letters. At least 4 characters")
    /// Selected
    internal static let selected = T.tr("Localizable", "voiceover__selected", fallback: "Selected")
    /// Service deleted
    internal static let serviceDeleted = T.tr("Localizable", "voiceover__service_deleted", fallback: "Service deleted")
    /// %@ service icon
    internal static func serviceIcon(_ p1: Any) -> String {
      return T.tr("Localizable", "voiceover__service_icon", String(describing: p1), fallback: "%@ service icon")
    }
    /// Service label with name %@ and color %@
    internal static func serviceLabelWithNameAndColor(_ p1: Any, _ p2: Any) -> String {
      return T.tr("Localizable", "voiceover__service_label_with_name_and_color", String(describing: p1), String(describing: p2), fallback: "Service label with name %@ and color %@")
    }
    /// Service name: %@
    internal static func serviceName(_ p1: Any) -> String {
      return T.tr("Localizable", "voiceover__service_name", String(describing: p1), fallback: "Service name: %@")
    }
    /// Show Secret Key
    internal static let showServiceKey = T.tr("Localizable", "voiceover__show_service_key", fallback: "Show Secret Key")
    /// Use Sort to set service sorting
    internal static let sortByTitle = T.tr("Localizable", "voiceover__sort_by_title", fallback: "Use Sort to set service sorting")
    /// Loading content
    internal static let spinner = T.tr("Localizable", "voiceover__spinner", fallback: "Loading content")
    /// Token %@. Tap to copy
    internal static func tokenTapToCopy(_ p1: Any) -> String {
      return T.tr("Localizable", "voiceover__token_tap_to_copy", String(describing: p1), fallback: "Token %@. Tap to copy")
    }
    /// Use the Add Service button to add a new service
    internal static let useAddServiceButtonTitle = T.tr("Localizable", "voiceover__use_add_service_button_title", fallback: "Use the Add Service button to add a new service")
  }
  internal enum Watch {
    /// The 2FAS watchOS app is a companion to the 2FAS Auth mobile app. 
    /// 
    /// It will display Tokens backed up using iCloud sync.
    internal static let intro = T.tr("Localizable", "watch__intro", fallback: "The 2FAS watchOS app is a companion to the 2FAS Auth mobile app. \n\nIt will display Tokens backed up using iCloud sync.")
    /// Follow these instructions to pair your watch app.
    internal static let introStep1 = T.tr("Localizable", "watch__intro_step1", fallback: "Follow these instructions to pair your watch app.")
    /// Go to "2FAS Backup" settings in 2FAS Auth app on your iPhone.
    internal static let introStep2 = T.tr("Localizable", "watch__intro_step2", fallback: "Go to \"2FAS Backup\" settings in 2FAS Auth app on your iPhone.")
    /// Ensure that iCloud Backup is synced and iCloud Keychain is enabled in iOS system settings.
    internal static let introStep3 = T.tr("Localizable", "watch__intro_step3", fallback: "Ensure that iCloud Backup is synced and iCloud Keychain is enabled in iOS system settings.")
    /// Select "Manage Paired Apple Watches".
    internal static let introStep4 = T.tr("Localizable", "watch__intro_step4", fallback: "Select \"Manage Paired Apple Watches\".")
    /// Tap "+" and scan the QR code from the next page.
    internal static let introStep5 = T.tr("Localizable", "watch__intro_step5", fallback: "Tap \"+\" and scan the QR code from the next page.")
    /// You can now close this window. Sync can take some time.
    internal static let introStep6 = T.tr("Localizable", "watch__intro_step6", fallback: "You can now close this window. Sync can take some time.")
  }
  internal enum Widget {
    /// Open 2FAS Auth to load your services
    internal static let localDataUnavailable = T.tr("Localizable", "widget__local_data_unavailable", fallback: "Open 2FAS Auth to load your services")
    /// My secured account
    internal static let mySecuredAccount = T.tr("Localizable", "widget__my_secured_account", fallback: "My secured account")
    /// Hold and select service to activate widget...
    internal static let noSelectedServices = T.tr("Localizable", "widget__no_selected_services", fallback: "Hold and select service to activate widget...")
    /// There are no services in the app available for selection
    internal static let noServices = T.tr("Localizable", "widget__no_services", fallback: "There are no services in the app available for selection")
    /// Widget functionality is not enabled in 2FAS Settings section
    internal static let notEnabled = T.tr("Localizable", "widget__not_enabled", fallback: "Widget functionality is not enabled in 2FAS Settings section")
    /// Widget functionality is not enabled in 2FAS Settings section and there are no services in the app available for selection
    internal static let notEnabledNoServices = T.tr("Localizable", "widget__not_enabled_no_services", fallback: "Widget functionality is not enabled in 2FAS Settings section and there are no services in the app available for selection")
    /// Open 2FAS Auth
    internal static let openApp = T.tr("Localizable", "widget__open_app", fallback: "Open 2FAS Auth")
    /// Quick access to 2FAS Auth
    internal static let openAppDescription = T.tr("Localizable", "widget__open_app_description", fallback: "Quick access to 2FAS Auth")
    /// Placeholder
    internal static let placeholder = T.tr("Localizable", "widget__placeholder", fallback: "Placeholder")
    /// Reveal your 2FAS Tokens for 60 seconds
    internal static let revealTokensLongMessage = T.tr("Localizable", "widget__reveal_tokens_long_message", fallback: "Reveal your 2FAS Tokens for 60 seconds")
    /// Reveal for 60 seconds
    internal static let revealTokensShortMessage = T.tr("Localizable", "widget__reveal_tokens_short_message", fallback: "Reveal for 60 seconds")
    /// Select Service you want to show on your 2FAS Widget
    internal static let selectServiceIntentDescription = T.tr("Localizable", "widget__select_service_intent_description", fallback: "Select Service you want to show on your 2FAS Widget")
    /// Service icon
    internal static let serviceIcon = T.tr("Localizable", "widget__service_icon", fallback: "Service icon")
    /// Select which Services you would like to display on the Widget. If no Services are available, make sure that you've enabled Widgets in app Settings section
    internal static let settingsDescription = T.tr("Localizable", "widget__settings_description", fallback: "Select which Services you would like to display on the Widget. If no Services are available, make sure that you've enabled Widgets in app Settings section")
    /// This size is not supported yet
    internal static let sizeNotSupported = T.tr("Localizable", "widget__size_not_supported", fallback: "This size is not supported yet")
    /// Token
    internal static let token = T.tr("Localizable", "widget__token", fallback: "Token")
  }
  internal enum Widgets {
    /// Expires in:
    internal static let expiresIn = T.tr("Localizable", "widgets__expires_in", fallback: "Expires in:")
    /// Widget settings
    internal static let settings = T.tr("Localizable", "widgets__settings", fallback: "Widget settings")
  }
}
// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension T {
  private static func tr(_ table: String, _ key: String, _ args: CVarArg..., fallback value: String) -> String {
    let format = BundleToken.bundle.localizedString(forKey: key, value: value, table: table)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}

// swiftlint:disable convenience_type
private final class BundleToken {
  static let bundle: Bundle = {
    #if SWIFT_PACKAGE
    return Bundle.module
    #else
    return Bundle(for: BundleToken.self)
    #endif
  }()
}
// swiftlint:enable convenience_type
