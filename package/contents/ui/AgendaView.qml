import QtQuick 2.0
import QtQuick.Controls
import QtQuick.Layouts 1.1
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

import "Shared.js" as Shared
import "LocaleFuncs.js" as LocaleFuncs

Item {
	id: agendaView
	property bool narrowLayout: false
	property real footerHeight: 0

	readonly property int scrollbarWidth: width - agendaScrollView.viewportWidth

	property color inProgressColor: appletConfig.agendaInProgressColor
	property int inProgressFontWeight: Font.Bold

	property color isOverdueColor: Kirigami.Theme.negativeTextColor
	property int isOverdueFontWeight: Font.Bold

	// Edit forms currently open; PopupView holds agenda repopulates while > 0.
	property int openEditForms: 0
	function editFormToggled(open) {
		openEditForms = Math.max(0, openEditForms + (open ? 1 : -1))
	}

	// Shared width of the date and weather columns so all rows line up.
	property int maxWeatherColumnWidth: 0
	readonly property int dateColumnWidth: Math.max(appletConfig.agendaDateColumnWidth, maxWeatherColumnWidth)
	function updateWeatherColumnWidth() {
		Qt.callLater(agendaView.recalcWeatherColumnWidth)
	}
	function recalcWeatherColumnWidth() {
		var w = 0
		for (var i = 0; i < agendaRepeater.count; i++) {
			var item = agendaRepeater.itemAt(i)
			if (item) {
				w = Math.max(w, item.weatherColumnImplicitWidth)
			}
		}
		maxWeatherColumnWidth = w
	}

	signal newEventFormOpened(var agendaItem, var calendarSelector)
	signal submitNewEventForm(string calendarId, var date, string text, var timing)

	Connections {
		target: eventModel
		function onEventCreated(calendarId, data) {
			notificationManager.notify({
				appName: i18n("Event Calendar"),
				appIcon: "resource-calendar-insert",
				// expireTimeout: 10000,
				summary: data.summary,
				body: LocaleFuncs.formatEventDuration(data, {
					relativeDate: timeModel.currentTime,
					clock24h: appletConfig.clock24h,
				})
			})
		}
		function onEventDeleted(calendarId, eventId, data) {
			logger.logJSON('AgendaView.onEventDeleted', data)
			notificationManager.notify({
				appName: i18n("Event Calendar"),
				appIcon: "user-trash-symbolic",
				// expireTimeout: 10000,
				summary: data.summary,
				body: LocaleFuncs.formatEventDuration(data, {
					relativeDate: timeModel.currentTime,
					clock24h: appletConfig.clock24h,
				})
			})
		}
	}

		ScrollView {
			id: agendaScrollView
			anchors.fill: parent
			anchors.bottomMargin: agendaView.footerHeight
			// clip: true
			// QtQuick.Controls 2 ScrollView doesn't expose `viewport` (old API).
			// Use the internal Flickable as the viewport reference instead.
			readonly property var __flickable: contentItem
			readonly property int viewportWidth: __flickable ? __flickable.width : width
			readonly property int viewportHeight: __flickable ? __flickable.height : height
			readonly property int scrollY: (__flickable && typeof __flickable.contentY === "number") ? __flickable.contentY : 0

		// onScrollYChanged: console.log('scrollY', scrollY)

		ColumnLayout {
			id: agendaColumn
			width: agendaScrollView.viewportWidth
			spacing: appletConfig.agendaDaySpacing

			Repeater {
				id: agendaRepeater

				model: root.agendaModel
				delegate: AgendaListItem {
					width: parent.width
					// onHeightChanged: {
					// 	if (scrollToIndexTimer.running) {
					// 		scrollToIndexTimer.updatePosition()
					// 	}
					// }
					
					// Component.onCompleted: console.log(Date.now(), 'AgendaListItem.onCompleted', index)
					// Component.onDestruction: console.log(Date.now(), 'AgendaListItem.onDestruction', index)
				}
			}
		}

		function getCurrentAgendaItem() {
			if (agendaRepeater.count === 0 || scrollY < 0) {
				return null
			} else {
				var offsetY = 0
				for (var i = 0; i < agendaRepeater.count; i++) {
					var agendaListItem = agendaRepeater.itemAt(i)
					offsetY += agendaListItem ? agendaListItem.height : 0
					// console.log('\t', i, agendaListItem, agendaListItem.height)
					if (i != agendaRepeater.count-1) {
						offsetY += agendaColumn.spacing
					}

					if (offsetY >= scrollY) {
						return agendaListItem
					}
				}
				return null
			}
		}

		function getItemOffsetY(index) {
			// console.log('getItemOffsetY', index)
			if (index <= 0) {
				return 0
			} else if (index < agendaRepeater.count) {
				// console.log('\t', index < agendaRepeater.count)
				var offsetY = 0
				for (var i = 0; i < Math.min(index, agendaRepeater.count); i++) {
					var agendaListItem = agendaRepeater.itemAt(i)
					offsetY += agendaListItem ? agendaListItem.height : 0
					// console.log('\t', i, agendaListItem, agendaListItem.height)
					if (i != agendaRepeater.count-1) {
						offsetY += agendaColumn.spacing
					}
				}
				return offsetY
			} else { // index >= agendaRepeater.count
				return agendaScrollView.contentHeight
			}
		}

			function scrollToY(offsetY) {
				if (!__flickable || typeof __flickable.contentY !== "number") {
					return
				}
				__flickable.contentY = Math.max(0, Math.min(offsetY, contentHeight - viewportHeight))
			}

		function positionViewAtBeginning() {
			scrollToY(0)
		}

		function positionViewAtIndex(i) {
			var offsetY = getItemOffsetY(i)
			scrollToY(offsetY)
		}

		function positionViewAtEvent(agendaItemIndex, eventIndex) {
			var offsetY = getItemOffsetY(agendaItemIndex)
			var agendaListItem = agendaRepeater.itemAt(agendaItemIndex)
			offsetY += agendaListItem.getEventOffset(eventIndex)
			scrollToY(offsetY)
		}

		function positionViewAtTask(agendaItemIndex, taskIndex) {
			var offsetY = getItemOffsetY(agendaItemIndex)
			var agendaListItem = agendaRepeater.itemAt(agendaItemIndex)
			var eventIndex = agendaListItem.agendaItemEvents.count + taskIndex
			offsetY += agendaListItem.getEventOffset(eventIndex)
			scrollToY(offsetY)
		}

		function positionViewAtEnd() {
			scrollToY(contentHeight)
		}
	}

	// TODO: properly detect when all events have completed loading
	Timer {
		id: scrollToIndexTimer
		property int itemIndex: -1
		interval: 400 // Give events time to populate
		onTriggered: updatePosition()
		function scrollTo(i) {
			itemIndex = i
			restart()
		}
		function updatePosition() {
			// console.log('updatePosition', itemIndex, Date.now())
			agendaScrollView.positionViewAtIndex(itemIndex)
		}
	}

	function scrollToTop() {
		agendaScrollView.positionViewAtBeginning()
	}

	function scrollToDate(date) {
		for (var i = 0; i < root.agendaModel.count; i++) {
			var agendaItem = root.agendaModel.get(i)
			if (Shared.isSameDate(date, agendaItem.date)) {
				agendaScrollView.positionViewAtIndex(i)
				scrollToIndexTimer.scrollTo(i)
				return
			} else if (Shared.isDateEarlier(date, agendaItem.date)) {
				// If the date is smaller than the current agendaItem.date, scroll to the previous agendaItem.
				if (i > 0) {
					agendaScrollView.positionViewAtIndex(i-1)
					scrollToIndexTimer.scrollTo(i-1)
				} else {
					agendaScrollView.positionViewAtBeginning()
				}
				return
			}
		}
		// If the date is greater than any item in the agenda, scroll to the bottom.
		agendaScrollView.positionViewAtEnd()
	}

}
