// Version 5

import QtQuick 2.0
import QtQuick.Layouts 1.0
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.kcmutils as KCM

/*
 * Plasmoid config pages are loaded in a config dialog, not in System Settings.
 * Plasma 6 expects config pages to be KCMs; SimpleKCM also avoids noisy
 * "Setting initial properties failed" logs when Plasma injects cfg_ values.
 *
 * This wrapper also restores the old `units`/`theme` globals many pages assume.
 */
KCM.SimpleKCM {
	id: page

	readonly property bool __eventCalendarConfigPage: true
	readonly property int pagePadding: Kirigami.Units.largeSpacing

	// KCM.SimpleKCM already applies a small Breeze margin, but the widget's config
	// pages are dense; give them a bit more breathing room.
	topPadding: pagePadding
	leftPadding: pagePadding
	rightPadding: pagePadding
	bottomPadding: pagePadding

	function _cfgProp(key) {
		return "cfg_" + key
	}

	function _cfgDefaultProp(key) {
		return "cfg_" + key + "Default"
	}

	function getConfigValue(key, fallbackValue) {
		if (!key) return fallbackValue
		var prop = _cfgProp(key)
		// Prefer cfg_ values (apply/discard semantics in the config dialog).
		if ((prop in page) && typeof page[prop] !== "undefined") {
			return page[prop]
		}
		// Fallback for non-config-dialog usage.
		if (typeof plasmoid !== "undefined"
			&& plasmoid
			&& plasmoid.configuration
			&& typeof plasmoid.configuration[key] !== "undefined"
		) {
			return plasmoid.configuration[key]
		}
		return fallbackValue
	}

	function getConfigDefaultValue(key, fallbackValue) {
		if (!key) return fallbackValue
		var prop = _cfgDefaultProp(key)
		if ((prop in page) && typeof page[prop] !== "undefined") {
			return page[prop]
		}
		var legacyKey = key + "Default"
		if (typeof plasmoid !== "undefined"
			&& plasmoid
			&& plasmoid.configuration
			&& typeof plasmoid.configuration[legacyKey] !== "undefined"
		) {
			return plasmoid.configuration[legacyKey]
		}
		return fallbackValue
	}

	function setConfigValue(key, value) {
		if (!key) return
		var prop = _cfgProp(key)
		if (prop in page) {
			page[prop] = value
			return
		}
		// Fallback for non-config-dialog usage.
		if (typeof plasmoid !== "undefined" && plasmoid && plasmoid.configuration) {
			plasmoid.configuration[key] = value
		}
	}

	//--- Apply only what this page changed
	// Plasma's saveConfig() writes every cfg_* key back. Keys the user didn't touch here are
	// re-synced to the live config first, so runtime writes (token refresh, etc) survive Apply.
	property var _liveConfigSnapshot: ({})

	function _liveConfig() {
		if (typeof plasmoid !== "undefined" && plasmoid && plasmoid.configuration
			&& typeof plasmoid.configuration.keys === "function"
		) {
			return plasmoid.configuration
		}
		return null
	}

	// Comparable form of a config value (arrays, colors, dates included).
	function _configSignature(value) {
		if (typeof value === "undefined") return "\u0000undefined"
		if (value === null) return "\u0000null"
		var s = ""
		try {
			s = JSON.stringify(value)
		} catch (e) {}
		return typeof value + ":" + s + "|" + value.toString()
	}

	function _snapshotLiveConfig() {
		var config = _liveConfig()
		if (!config) return
		var snapshot = {}
		var keys = config.keys()
		for (var i = 0; i < keys.length; i++) {
			snapshot[keys[i]] = _configSignature(config[keys[i]])
		}
		_liveConfigSnapshot = snapshot
	}

	// Pages that override saveConfig() must call this first.
	function preserveRuntimeConfig() {
		var config = _liveConfig()
		if (!config) return
		var keys = config.keys()
		for (var i = 0; i < keys.length; i++) {
			var key = keys[i]
			var prop = _cfgProp(key)
			if (!(prop in page) || !(key in _liveConfigSnapshot)) continue
			var snapshot = _liveConfigSnapshot[key]
			if (_configSignature(page[prop]) !== snapshot) continue // Changed on this page
			if (_configSignature(config[key]) === snapshot) continue // Unchanged at runtime
			page[prop] = config[key]
		}
		// Re-snapshot once Plasma has written the config.
		Qt.callLater(_snapshotLiveConfig)
	}

	function saveConfig() {
		preserveRuntimeConfig()
	}

	Component.onCompleted: _snapshotLiveConfig()

	// BEGIN AUTOGEN CFG (main.xml)
	// Plasma injects cfg_* and cfg_*Default into each config page. Declare them here to
	// avoid noisy "Setting initial properties failed" logs and to keep pages compatible
	// with both cfg_* binding and direct plasmoid.configuration usage.
	property var cfg_debugging
	property var cfg_debuggingDefault
	property var cfg_pin
	property var cfg_pinDefault
	property var cfg_inlineCalendarInVerticalPanel
	property var cfg_inlineCalendarInVerticalPanelDefault
	property var cfg_widgetShowMeteogram
	property var cfg_widgetShowMeteogramDefault
	property var cfg_widgetShowTimer
	property var cfg_widgetShowTimerDefault
	property var cfg_widgetShowAgenda
	property var cfg_widgetShowAgendaDefault
	property var cfg_widgetShowCalendar
	property var cfg_widgetShowCalendarDefault
	property var cfg_timerSfxEnabled
	property var cfg_timerSfxEnabledDefault
	property var cfg_timerSfxFilepath
	property var cfg_timerSfxFilepathDefault
	property var cfg_timerRepeats
	property var cfg_timerRepeatsDefault
	property var cfg_clockFontFamily
	property var cfg_clockFontFamilyDefault
	property var cfg_clockTimeFormat1
	property var cfg_clockTimeFormat1Default
	property var cfg_clockTimeFormat2
	property var cfg_clockTimeFormat2Default
	property var cfg_clockShowLine2
	property var cfg_clockShowLine2Default
	property var cfg_clockLine2HeightRatio
	property var cfg_clockLine2HeightRatioDefault
	property var cfg_clockLineBold1
	property var cfg_clockLineBold1Default
	property var cfg_clockLineBold2
	property var cfg_clockLineBold2Default
	property var cfg_clockMaxHeight
	property var cfg_clockMaxHeightDefault
	property var cfg_clockMouseWheel
	property var cfg_clockMouseWheelDefault
	property var cfg_clockMouseWheelUp
	property var cfg_clockMouseWheelUpDefault
	property var cfg_clockMouseWheelDown
	property var cfg_clockMouseWheelDownDefault
	property var cfg_showOutlines
	property var cfg_showOutlinesDefault
	property var cfg_showBackground
	property var cfg_showBackgroundDefault
	property var cfg_topRowHeight
	property var cfg_topRowHeightDefault
	property var cfg_bottomRowHeight
	property var cfg_bottomRowHeightDefault
	property var cfg_leftColumnWidth
	property var cfg_leftColumnWidthDefault
	property var cfg_rightColumnWidth
	property var cfg_rightColumnWidthDefault
	property var cfg_v72Migration
	property var cfg_v72MigrationDefault
	property var cfg_v71Migration
	property var cfg_v71MigrationDefault
	property var cfg_widget_show_meteogram
	property var cfg_widget_show_meteogramDefault
	property var cfg_widget_show_timer
	property var cfg_widget_show_timerDefault
		property var cfg_widget_show_agenda
		property var cfg_widget_show_agendaDefault
		property var cfg_widget_show_calendar
		property var cfg_widget_show_calendarDefault
		property var cfg_widget_show_spacer
		property var cfg_widget_show_spacerDefault
		property var cfg_timer_sfx_enabled
		property var cfg_timer_sfx_enabledDefault
		property var cfg_timer_sfx_filepath
		property var cfg_timer_sfx_filepathDefault
		property var cfg_timer_repeats
		property var cfg_timer_repeatsDefault
		property var cfg_timer_in_taskbar
		property var cfg_timer_in_taskbarDefault
		property var cfg_timer_ends_at
		property var cfg_timer_ends_atDefault
		property var cfg_clock_fontfamily
		property var cfg_clock_fontfamilyDefault
		property var cfg_clock_timeformat
		property var cfg_clock_timeformatDefault
	property var cfg_clock_timeformat_2
	property var cfg_clock_timeformat_2Default
	property var cfg_clock_line_2
	property var cfg_clock_line_2Default
	property var cfg_clock_line_2_height_ratio
	property var cfg_clock_line_2_height_ratioDefault
	property var cfg_clock_line_1_bold
	property var cfg_clock_line_1_boldDefault
	property var cfg_clock_line_2_bold
		property var cfg_clock_line_2_boldDefault
		property var cfg_clock_maxheight
		property var cfg_clock_maxheightDefault
		property var cfg_clock_mousewheel
		property var cfg_clock_mousewheelDefault
		property var cfg_clock_mousewheel_up
		property var cfg_clock_mousewheel_upDefault
		property var cfg_clock_mousewheel_down
		property var cfg_clock_mousewheel_downDefault
	property var cfg_show_outlines
	property var cfg_show_outlinesDefault
	property var cfg_selectedTimeZones
	property var cfg_selectedTimeZonesDefault
	property var cfg_displayTimezoneAsCode
	property var cfg_displayTimezoneAsCodeDefault
	property var cfg_monthCurrentCustomTitleFormat
	property var cfg_monthCurrentCustomTitleFormatDefault
	property var cfg_monthShowBorder
	property var cfg_monthShowBorderDefault
	property var cfg_monthShowWeekNumbers
	property var cfg_monthShowWeekNumbersDefault
	property var cfg_monthDayDoubleClick
	property var cfg_monthDayDoubleClickDefault
	property var cfg_monthEventBadgeType
	property var cfg_monthEventBadgeTypeDefault
	property var cfg_monthHolidayMarkerColor
	property var cfg_monthHolidayMarkerColorDefault
	property var cfg_monthTodayStyle
	property var cfg_monthTodayStyleDefault
	property var cfg_monthCellRadius
	property var cfg_monthCellRadiusDefault
	property var cfg_firstDayOfWeek
	property var cfg_firstDayOfWeekDefault
	property var cfg_monthHighlightCurrentDayWeek
	property var cfg_monthHighlightCurrentDayWeekDefault
	property var cfg_monthHeightSingleColumn
	property var cfg_monthHeightSingleColumnDefault
	property var cfg_month_show_border
	property var cfg_month_show_borderDefault
	property var cfg_month_show_weeknumbers
	property var cfg_month_show_weeknumbersDefault
	property var cfg_month_eventbadge_type
	property var cfg_month_eventbadge_typeDefault
	property var cfg_month_today_style
	property var cfg_month_today_styleDefault
	property var cfg_month_cell_radius
	property var cfg_month_cell_radiusDefault
	property var cfg_twoColumns
	property var cfg_twoColumnsDefault
	property var cfg_agendaShowWeather
	property var cfg_agendaShowWeatherDefault
	property var cfg_agendaWeatherOnRight
	property var cfg_agendaWeatherOnRightDefault
	property var cfg_agendaWeatherShowIcon
	property var cfg_agendaWeatherShowIconDefault
	property var cfg_agendaWeatherIconHeight
	property var cfg_agendaWeatherIconHeightDefault
	property var cfg_agendaWeatherShowText
	property var cfg_agendaWeatherShowTextDefault
	property var cfg_agendaBreakupMultiDayEvents
	property var cfg_agendaBreakupMultiDayEventsDefault
	property var cfg_agendaNewEventRememberCalendar
	property var cfg_agendaNewEventRememberCalendarDefault
	property var cfg_agendaNewEventLastCalendarId
	property var cfg_agendaNewEventLastCalendarIdDefault
	property var cfg_agendaInProgressColor
	property var cfg_agendaInProgressColorDefault
	property var cfg_agendaFontSize
	property var cfg_agendaFontSizeDefault
	property var cfg_agendaDaySpacing
	property var cfg_agendaDaySpacingDefault
	property var cfg_agendaEventSpacing
	property var cfg_agendaEventSpacingDefault
	property var cfg_agendaMaxDescriptionLines
	property var cfg_agendaMaxDescriptionLinesDefault
	property var cfg_agendaShowEventDescription
	property var cfg_agendaShowEventDescriptionDefault
	property var cfg_agendaShowEventHangoutLink
	property var cfg_agendaShowEventHangoutLinkDefault
	property var cfg_agendaCondensedAllDayEvent
	property var cfg_agendaCondensedAllDayEventDefault
	property var cfg_agendaPlaceOverdueTasksOnToday
	property var cfg_agendaPlaceOverdueTasksOnTodayDefault
	property var cfg_agenda_newevent_remember_calendar
	property var cfg_agenda_newevent_remember_calendarDefault
	property var cfg_agenda_newevent_last_calendar_id
	property var cfg_agenda_newevent_last_calendar_idDefault
	property var cfg_agenda_weather_show_icon
	property var cfg_agenda_weather_show_iconDefault
	property var cfg_agenda_weather_icon_height
	property var cfg_agenda_weather_icon_heightDefault
	property var cfg_agenda_weather_show_text
	property var cfg_agenda_weather_show_textDefault
	property var cfg_agenda_breakup_multiday_events
	property var cfg_agenda_breakup_multiday_eventsDefault
	property var cfg_agenda_inProgressColor
	property var cfg_agenda_inProgressColorDefault
	property var cfg_agenda_fontSize
	property var cfg_agenda_fontSizeDefault
	property var cfg_eventsPollInterval
	property var cfg_eventsPollIntervalDefault
	property var cfg_icalCalendarList
	property var cfg_icalCalendarListDefault
	property var cfg_eventReminderNotificationEnabled
	property var cfg_eventReminderNotificationEnabledDefault
	property var cfg_eventReminderSfxEnabled
	property var cfg_eventReminderSfxEnabledDefault
	property var cfg_eventReminderSfxPath
	property var cfg_eventReminderSfxPathDefault
	property var cfg_eventReminderMinutesBefore
	property var cfg_eventReminderMinutesBeforeDefault
	property var cfg_eventStartingNotificationEnabled
	property var cfg_eventStartingNotificationEnabledDefault
	property var cfg_eventStartingSfxEnabled
	property var cfg_eventStartingSfxEnabledDefault
	property var cfg_eventStartingSfxPath
	property var cfg_eventStartingSfxPathDefault
	property var cfg_enabledCalendarPlugins
	property var cfg_enabledCalendarPluginsDefault
	property var cfg_pimEnabledCalendars
	property var cfg_pimEnabledCalendarsDefault
	property var cfg_latestClientId
	property var cfg_latestClientIdDefault
	property var cfg_latestClientSecret
	property var cfg_latestClientSecretDefault
	property var cfg_sessionClientId
	property var cfg_sessionClientIdDefault
	property var cfg_sessionClientSecret
	property var cfg_sessionClientSecretDefault
	property var cfg_accessToken
	property var cfg_accessTokenDefault
	property var cfg_accessTokenType
	property var cfg_accessTokenTypeDefault
	property var cfg_accessTokenExpiresAt
	property var cfg_accessTokenExpiresAtDefault
	property var cfg_refreshToken
	property var cfg_refreshTokenDefault
	property var cfg_calendarList
	property var cfg_calendarListDefault
	property var cfg_calendarIdList
	property var cfg_calendarIdListDefault
	property var cfg_tasklistList
	property var cfg_tasklistListDefault
	property var cfg_tasklistIdList
	property var cfg_tasklistIdListDefault
	property var cfg_account2SessionClientId
	property var cfg_account2SessionClientIdDefault
	property var cfg_account2SessionClientSecret
	property var cfg_account2SessionClientSecretDefault
	property var cfg_account2AccessToken
	property var cfg_account2AccessTokenDefault
	property var cfg_account2AccessTokenType
	property var cfg_account2AccessTokenTypeDefault
	property var cfg_account2AccessTokenExpiresAt
	property var cfg_account2AccessTokenExpiresAtDefault
	property var cfg_account2RefreshToken
	property var cfg_account2RefreshTokenDefault
	property var cfg_account2CalendarList
	property var cfg_account2CalendarListDefault
	property var cfg_account2CalendarIdList
	property var cfg_account2CalendarIdListDefault
	property var cfg_account2TasklistList
	property var cfg_account2TasklistListDefault
	property var cfg_account2TasklistIdList
	property var cfg_account2TasklistIdListDefault
	property var cfg_account3SessionClientId
	property var cfg_account3SessionClientIdDefault
	property var cfg_account3SessionClientSecret
	property var cfg_account3SessionClientSecretDefault
	property var cfg_account3AccessToken
	property var cfg_account3AccessTokenDefault
	property var cfg_account3AccessTokenType
	property var cfg_account3AccessTokenTypeDefault
	property var cfg_account3AccessTokenExpiresAt
	property var cfg_account3AccessTokenExpiresAtDefault
	property var cfg_account3RefreshToken
	property var cfg_account3RefreshTokenDefault
	property var cfg_account3CalendarList
	property var cfg_account3CalendarListDefault
	property var cfg_account3CalendarIdList
	property var cfg_account3CalendarIdListDefault
	property var cfg_account3TasklistList
	property var cfg_account3TasklistListDefault
	property var cfg_account3TasklistIdList
	property var cfg_account3TasklistIdListDefault
	property var cfg_account4SessionClientId
	property var cfg_account4SessionClientIdDefault
	property var cfg_account4SessionClientSecret
	property var cfg_account4SessionClientSecretDefault
	property var cfg_account4AccessToken
	property var cfg_account4AccessTokenDefault
	property var cfg_account4AccessTokenType
	property var cfg_account4AccessTokenTypeDefault
	property var cfg_account4AccessTokenExpiresAt
	property var cfg_account4AccessTokenExpiresAtDefault
	property var cfg_account4RefreshToken
	property var cfg_account4RefreshTokenDefault
	property var cfg_account4CalendarList
	property var cfg_account4CalendarListDefault
	property var cfg_account4CalendarIdList
	property var cfg_account4CalendarIdListDefault
	property var cfg_account4TasklistList
	property var cfg_account4TasklistListDefault
	property var cfg_account4TasklistIdList
	property var cfg_account4TasklistIdListDefault
	property var cfg_account5SessionClientId
	property var cfg_account5SessionClientIdDefault
	property var cfg_account5SessionClientSecret
	property var cfg_account5SessionClientSecretDefault
	property var cfg_account5AccessToken
	property var cfg_account5AccessTokenDefault
	property var cfg_account5AccessTokenType
	property var cfg_account5AccessTokenTypeDefault
	property var cfg_account5AccessTokenExpiresAt
	property var cfg_account5AccessTokenExpiresAtDefault
	property var cfg_account5RefreshToken
	property var cfg_account5RefreshTokenDefault
	property var cfg_account5CalendarList
	property var cfg_account5CalendarListDefault
	property var cfg_account5CalendarIdList
	property var cfg_account5CalendarIdListDefault
	property var cfg_account5TasklistList
	property var cfg_account5TasklistListDefault
	property var cfg_account5TasklistIdList
	property var cfg_account5TasklistIdListDefault
	property var cfg_googleEventClickAction
	property var cfg_googleEventClickActionDefault
		property var cfg_googleHideGoalsDesc
		property var cfg_googleHideGoalsDescDefault
		property var cfg_googleBirthdayColor
		property var cfg_googleBirthdayColorDefault
		property var cfg_googleTasksHideCompleted
		property var cfg_googleTasksHideCompletedDefault
		property var cfg_access_token
		property var cfg_access_tokenDefault
		property var cfg_access_token_type
		property var cfg_access_token_typeDefault
		property var cfg_access_token_expires_at
		property var cfg_access_token_expires_atDefault
		property var cfg_refresh_token
		property var cfg_refresh_tokenDefault
		property var cfg_calendar_list
		property var cfg_calendar_listDefault
		property var cfg_calendar_id_list
		property var cfg_calendar_id_listDefault
		property var cfg_device_code
		property var cfg_device_codeDefault
		property var cfg_user_code
		property var cfg_user_codeDefault
		property var cfg_user_code_verification_url
		property var cfg_user_code_verification_urlDefault
		property var cfg_user_code_expires_at
		property var cfg_user_code_expires_atDefault
		property var cfg_user_code_interval
		property var cfg_user_code_intervalDefault
		property var cfg_events_pollinterval
		property var cfg_events_pollintervalDefault
	property var cfg_openMeteoLocationName
	property var cfg_openMeteoLocationNameDefault
		property var cfg_openMeteoLatitude
		property var cfg_openMeteoLatitudeDefault
		property var cfg_openMeteoLongitude
		property var cfg_openMeteoLongitudeDefault
		property var cfg_weatherCanadaCityId
		property var cfg_weatherCanadaCityIdDefault
	property var cfg_weatherService
	property var cfg_weatherServiceDefault
	property var cfg_weatherUnits
	property var cfg_weatherUnitsDefault
	property var cfg_weatherMockPrecipitation
	property var cfg_weatherMockPrecipitationDefault
	property var cfg_meteogramHours
	property var cfg_meteogramHoursDefault
	property var cfg_meteogramTextColor
	property var cfg_meteogramTextColorDefault
	property var cfg_meteogramGridColor
	property var cfg_meteogramGridColorDefault
	property var cfg_meteogramRainColor
	property var cfg_meteogramRainColorDefault
	property var cfg_meteogramPositiveTempColor
	property var cfg_meteogramPositiveTempColorDefault
	property var cfg_meteogramNegativeTempColor
	property var cfg_meteogramNegativeTempColorDefault
	property var cfg_meteogramIconColor
	property var cfg_meteogramIconColorDefault
	property var cfg_weather_app_id
	property var cfg_weather_app_idDefault
	property var cfg_weather_city_id
	property var cfg_weather_city_idDefault
	property var cfg_weather_canada_city_id
	property var cfg_weather_canada_city_idDefault
	property var cfg_weather_service
	property var cfg_weather_serviceDefault
	property var cfg_weather_units
	property var cfg_weather_unitsDefault
	property var cfg_meteogram_hours
	property var cfg_meteogram_hoursDefault
	property var cfg_meteogram_textColor
	property var cfg_meteogram_textColorDefault
	property var cfg_meteogram_gridColor
	property var cfg_meteogram_gridColorDefault
	property var cfg_meteogram_rainColor
	property var cfg_meteogram_rainColorDefault
	property var cfg_meteogram_positiveTempColor
	property var cfg_meteogram_positiveTempColorDefault
	property var cfg_meteogram_negativeTempColor
	property var cfg_meteogram_negativeTempColorDefault
	property var cfg_meteogram_iconColor
	property var cfg_meteogram_iconColorDefault
	// END AUTOGEN CFG (main.xml)


	default property alias _contentChildren: content.data
	implicitHeight: content.implicitHeight

	property bool showAppletVersion: false

	ColumnLayout {
		id: content
		Layout.fillWidth: true
		spacing: Kirigami.Units.largeSpacing

		// Workaround for crash when using default on a Layout.
		// https://bugreports.qt.io/browse/QTBUG-52490
		Component.onDestruction: {
			while (children.length > 0) {
				children[children.length - 1].parent = page
			}
		}
	}

	Loader {
		id: appletVersionLoader
		active: page.showAppletVersion
		visible: active
		source: "AppletVersion.qml"
		anchors.right: parent.right
		anchors.bottom: parent.top
	}
}
