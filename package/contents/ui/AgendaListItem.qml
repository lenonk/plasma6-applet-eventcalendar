import QtQuick 2.0
import QtQuick.Controls
import QtQuick.Layouts 1.1
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

import "Shared.js" as Shared
import "./weather/WeatherApi.js" as WeatherApi

GridLayout {
	id: agendaListItem
	readonly property int agendaItemIndex: index
	columnSpacing: 0
	property var agendaItemEvents: model.events
	property var agendaItemTasks: model.tasks
	property date agendaItemDate: model.date
	property bool agendaItemIsToday: false
	function checkIfToday() {
		agendaItemIsToday = timeModel.currentTime && model.date ? Shared.isSameDate(timeModel.currentTime, model.date) : false
		// console.log('checkIfToday()', agendaListItem.agendaItemIsToday, timeModel.currentTime, model.date)
	}
	Component.onCompleted: agendaListItem.checkIfToday()
	Connections {
		target: timeModel
		function onLoaded() { agendaListItem.checkIfToday() }
		function onDateChanged() { agendaListItem.checkIfToday() }
	}
	property bool agendaItemInProgress: agendaItemIsToday
	property bool weatherOnRight: plasmoid.configuration.agendaWeatherOnRight
	property alias tasksRepeater: tasksRepeater
	property alias eventsRepeater: eventsRepeater

	Connections {
		target: agendaModel
		function onPopulatingChanged() {
			if (!agendaModel.populating) {
				agendaListItem.reset()
			}
		}
	}
	// Keep a half-typed new event open across repopulates while this row shows the same date.
	property date newEventFormDate
	property bool newEventFormSubmitted: false
	Connections {
		target: agendaView
		function onSubmitNewEventForm(calendarId, date, text) {
			if (newEventForm.active && Shared.isSameDate(date, agendaListItem.newEventFormDate)) {
				agendaListItem.newEventFormSubmitted = true
			}
		}
	}
	function reset() {
		if (newEventForm.active && (newEventFormSubmitted || !Shared.isSameDate(newEventFormDate, model.date))) {
			newEventForm.active = false
		}
		newEventFormSubmitted = false
		agendaListItem.checkIfToday()
	}

	// readonly property int itemOffset: agendaScrollView.getItemOffsetY(index)
	// readonly property int scrollOffset: agendaScrollView.scrollY - itemOffset
	// readonly property bool isCurrentItem: 0 <= scrollOffset && scrollOffset < height
	// onItemOffsetChanged: console.log(index, 'itemOffset', itemOffset)

	// AgendaView widens every row's date/weather column to the widest weather column.
	readonly property int weatherColumnImplicitWidth: weatherLinkRect.visible ? weatherLinkRect.implicitWidth : 0
	onWeatherColumnImplicitWidthChanged: agendaView.updateWeatherColumnWidth()
	Component.onDestruction: {
		if (agendaView) {
			agendaView.updateWeatherColumnWidth()
		}
	}

	LinkRect {
		id: weatherLinkRect
		visible: plasmoid.configuration.agendaShowWeather && agendaModel.showDailyWeather
			&& (!agendaView.narrowLayout || showWeather)
		Layout.alignment: Qt.AlignTop
		Layout.column: agendaView.narrowLayout ? 0 : (weatherOnRight ? 2 : 0)
		Layout.row: agendaView.narrowLayout ? 1 : 0
		Layout.fillWidth: agendaView.narrowLayout
		Layout.minimumWidth: agendaView.narrowLayout ? 0 : agendaView.dateColumnWidth
		implicitWidth: agendaView.narrowLayout ? 0 : itemWeatherColumn.implicitWidth
		implicitHeight: itemWeatherColumn.implicitHeight

		// readonly property int maxOffset: agendaListItem.height - height
		// Layout.topMargin: agendaListItem.isCurrentItem ? Math.min(maxOffset, agendaListItem.scrollOffset) : 0

		GridLayout {
			id: itemWeatherColumn
			Layout.alignment: Qt.AlignTop
			columns: agendaView.narrowLayout ? 1 + (weatherIconItem.visible ? 1 : 0) + (itemWeatherText.visible ? 1 : 0) : 1
			columnSpacing: agendaView.narrowLayout ? Kirigami.Units.smallSpacing : 0
			rowSpacing: 0
			width: agendaView.narrowLayout ? Math.max(0, parent.width - Kirigami.Units.smallSpacing * 2) : implicitWidth
			anchors.horizontalCenter: parent.horizontalCenter

						Item {
							id: weatherIconItem
							visible: showWeather && plasmoid.configuration.agendaWeatherShowIcon
					implicitWidth: agendaView.narrowLayout ? Math.max(weatherGlyph.width, weatherGlyph.childrenRect.width) : weatherGlyph.width
					// Text outlines paint outside the label's reported bounds.
					implicitHeight: agendaView.narrowLayout ? Math.max(weatherGlyph.height, weatherGlyph.childrenRect.height) + (weatherGlyph.showOutline ? Kirigami.Units.smallSpacing : 0) : weatherGlyph.height
					Layout.fillWidth: !agendaView.narrowLayout
					Layout.minimumWidth: agendaView.narrowLayout ? implicitWidth : 0
					Layout.maximumWidth: agendaView.narrowLayout ? implicitWidth : Number.POSITIVE_INFINITY

					FontIcon {
						id: weatherGlyph
						anchors.centerIn: parent
						color: agendaItemIsToday ? inProgressColor : Kirigami.Theme.textColor
						source: weatherIcon
						width: appletConfig.agendaWeatherIconSize
						height: appletConfig.agendaWeatherIconSize
						showOutline: plasmoid.configuration.showOutlines
					}
				}

					PlasmaComponents3.Label {
						id: itemWeatherText
				visible: showWeather && plasmoid.configuration.agendaWeatherShowText
				text: weatherText
						color: agendaItemIsToday ? inProgressColor : Kirigami.Theme.textColor
				opacity: agendaItemIsToday ? 1 : 0.75
				font.pointSize: -1
				font.pixelSize: appletConfig.agendaFontSize
				font.weight: agendaItemIsToday ? inProgressFontWeight : Font.Normal
				Layout.fillWidth: agendaView.narrowLayout
				Layout.minimumWidth: agendaView.narrowLayout ? 0 : implicitWidth
				Layout.alignment: agendaView.narrowLayout ? Qt.AlignVCenter : Qt.AlignHCenter
				elide: agendaView.narrowLayout ? Text.ElideRight : Text.ElideNone
			}

						PlasmaComponents3.Label {
						id: itemWeatherTemps
					visible: showWeather
					text: {
						var high = isNaN(model.tempHigh) ? '?' : model.tempHigh + '°'
						var low = isNaN(model.tempLow) ? '?' : model.tempLow + '°'
						return high + ' | ' + low
					}
							color: agendaItemIsToday ? inProgressColor : Kirigami.Theme.textColor
					opacity: agendaItemIsToday ? 1 : 0.75
					font.pointSize: -1
					font.pixelSize: appletConfig.agendaFontSize
					font.weight: agendaItemIsToday ? inProgressFontWeight : Font.Normal
					Layout.alignment: agendaView.narrowLayout ? Qt.AlignRight | Qt.AlignVCenter : Qt.AlignHCenter
				}
			}

		tooltipMainText: weatherDescription
		tooltipSubText: weatherNotes

		onLeftClicked: {
			// console.log('agendaItem.date.clicked', date)
			if (true) {
				// agenda_weather_clicked == "browser_viewcityforecast"
				WeatherApi.openCityUrl(plasmoid.configuration)
			}
		}
	}

	LinkRect {
		Layout.alignment: Qt.AlignTop
		Layout.column: agendaView.narrowLayout ? 0 : (weatherOnRight ? 0 : 1)
		Layout.row: 0
		Layout.fillWidth: agendaView.narrowLayout
		implicitWidth: agendaView.dateColumnWidth
		implicitHeight: itemDateColumn.implicitHeight

		// readonly property int maxOffset: agendaListItem.height - height
		// Layout.topMargin: agendaListItem.isCurrentItem ? Math.min(maxOffset, agendaListItem.scrollOffset) : 0

		ColumnLayout {
			id: itemDateColumn
			anchors.left: parent.left
			anchors.right: parent.right
			anchors.leftMargin: appletConfig.agendaColumnSpacing
			anchors.rightMargin: appletConfig.agendaColumnSpacing
			spacing: 0

				PlasmaComponents3.Label {
					id: itemDate
					text: date.toLocaleDateString(Qt.locale(), i18nc("agenda date format line 1", "MMM d"))
					color: agendaItemIsToday ? inProgressColor : Kirigami.Theme.textColor
				opacity: agendaItemIsToday ? 1 : 0.75
				font.pointSize: -1
				font.pixelSize: appletConfig.agendaFontSize
				font.weight: agendaItemIsToday ? inProgressFontWeight : Font.Normal
				Layout.fillWidth: true
				horizontalAlignment: agendaView.narrowLayout ? Text.AlignLeft : Text.AlignRight
			}

				PlasmaComponents3.Label {
					id: itemDay
					text: date.toLocaleDateString(Qt.locale(), i18nc("agenda date format line 2", "ddd"))
					color: agendaItemIsToday ? inProgressColor : Kirigami.Theme.textColor
				opacity: agendaItemIsToday ? 1 : 0.5
				font.pointSize: -1
				font.pixelSize: appletConfig.agendaFontSize
				font.weight: agendaItemIsToday ? inProgressFontWeight : Font.Normal
				Layout.fillWidth: true
				horizontalAlignment: agendaView.narrowLayout ? Text.AlignLeft : Text.AlignRight
			}
		}

		// Separator between date and events (matches the original look without stealing layout width).
			Rectangle {
				anchors.top: parent.top
				anchors.bottom: parent.bottom
				anchors.right: parent.right
				width: 1
				color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.15)
			}

		onLeftClicked: {
			// console.log('agendaItem.date.leftClicked', date)
			if (false) {
				// agenda_date_clicked == "browser_newevent"
				Shared.openGoogleCalendarNewEventUrl(date)
			} else if (true) {
				// agenda_date_clicked == "agenda_newevent"
				newEventForm.active = !newEventForm.active
			}
		}
	}

	ColumnLayout {
		id: eventListColumn
		Layout.alignment: Qt.AlignTop | Qt.AlignLeft
		Layout.column: agendaView.narrowLayout ? 0 : (weatherOnRight ? 1 : 2)
		Layout.row: agendaView.narrowLayout ? (weatherLinkRect.visible ? 2 : 1) : 0
		Layout.fillWidth: true
		spacing: appletConfig.agendaEventSpacing

		NewEventForm {
			id: newEventForm
			Layout.fillWidth: true
			onActiveChanged: {
				if (active) {
					agendaListItem.newEventFormDate = model.date
					agendaListItem.newEventFormSubmitted = false
				}
			}
		}

		ColumnLayout {
			id: eventsLayout
			spacing: appletConfig.agendaEventSpacing
			Layout.fillWidth: true

			Repeater {
				id: eventsRepeater
				model: agendaItemEvents

				delegate: AgendaEventItem {
					id: agendaEventItem
					width: parent.width
				}
			}

			Repeater {
				id: tasksRepeater
				model: agendaItemTasks

				delegate: AgendaTaskItem {
					id: agendaTaskItem
					width: parent.width
				}
			}
		}
	}

	function getEventOffset(index) {
		var yOffset = newEventForm.height + (agendaView.narrowLayout ? eventListColumn.y : 0)
		for (var i = 0; i < index && i < eventsRepeater.count; i++) {
			var item = eventsRepeater.itemAt(i)
			if (i > 0) {
				yOffset += eventsLayout.spacing
			}
			yOffset += item.height
		}
		for (var i = 0; i < tasksRepeater.count; i++) {
			var item = tasksRepeater.itemAt(i)
			var eventIndex = eventsRepeater.count + i
			if (eventIndex >= index) {
				break
			}
			if (i > 0 || eventsRepeater.count > 0) {
				yOffset += eventsLayout.spacing
			}
			yOffset += item.height
		}
		return yOffset
	}
}
