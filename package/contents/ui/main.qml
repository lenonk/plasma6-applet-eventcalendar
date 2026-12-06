import QtQuick
import QtQuick.Window
import QtQuick.Layouts 1.1
import QtQml

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.private.digitalclock as DigitalClock
import org.kde.kirigami as Kirigami

import "./lib"

PlasmoidItem {
	id: root

	Logger {
		id: logger
		name: 'eventcalendar'
		showDebug: plasmoid.configuration.debugging
		// showDebug: true
	}

	ConfigMigration { id: configMigration }
	AppletConfig { id: appletConfig }
	NotificationManager { id: notificationManager }
	NetworkMonitor { id: networkMonitor }

	property alias eventModel: eventModel
	property alias agendaModel: agendaModel
	
	TimeModel { id: timeModel }
	TimerModel { id: timerModel }
	EventModel { id: eventModel }
	UpcomingEvents { id: upcomingEvents }
	AgendaModel {
		id: agendaModel
		clipPastEvents: root.inlinePanelMode
		showAllDaysInMonth: !root.inlinePanelMode
		showEmptyDays: !root.inlinePanelMode
		eventModel: eventModel
		timeModel: timeModel
		Component.onCompleted: logger.debug('AgendaModel.onCompleted')
	}
	Logic { id: logic }

	FontLoader {
		source: "../fonts/weathericons-regular-webfont.ttf"
	}

	toolTipItem: Loader {
		id: tooltipLoader

		// Tooltip host may override width/height; use implicit sizes for stable sizing across hovers.
		Layout.minimumWidth: item ? item.implicitWidth : 0
		Layout.maximumWidth: item ? item.implicitWidth : 0
		Layout.minimumHeight: item ? item.implicitHeight : 0
		Layout.maximumHeight: item ? item.implicitHeight : 0

		source: "TooltipView.qml"
	}

	// org.kde.plasma.mediacontrollercompact
		Plasma5Support.DataSource {
			id: executable
			engine: "executable"
			connectedSources: []
			// Must be a handler, not a plain function, or sources are never released.
			onNewData: function(sourceName, data) {
				if (data["exit code"]) {
					logger.log('Mouse wheel command failed', sourceName, data["exit code"], data["stderr"])
				}
				disconnectSource(sourceName) // cmd finished
			}
		function getUniqueId(cmd) {
			// Note: we assume that 'cmd' is executed quickly so that a previous call
			// with the same 'cmd' has already finished (otherwise no new cmd will be
			// added because it is already in the list)
			// Workaround: We append spaces onto the user's command to workaround this.
			var cmd2 = cmd
			for (var i = 0; i < 10; i++) {
				if (executable.connectedSources.includes(cmd2)) {
					cmd2 += ' '
				}
			}
			return cmd2
		}
		function exec(cmd) {
			connectSource(getUniqueId(cmd))
		}
	}

	property Component clockComponent: ClockView {
		id: clock

		currentTime: timeModel.currentTime

			MouseArea {
				id: mouseArea
				anchors.fill: parent

			property int wheelDelta: 0

				onClicked: function(mouse) {
					if (mouse.button == Qt.LeftButton) {
						root.expanded = !root.expanded
					}
				}

				onWheel: function(wheel) {
					var delta = wheel.angleDelta.y || wheel.angleDelta.x
					wheelDelta += delta

				// Magic number 120 for common "one click"
				// See: https://doc.qt.io/qt-5/qml-qtquick-wheelevent.html#angleDelta-prop
				while (wheelDelta >= 120) {
					wheelDelta -= 120
					onScrollUp()
				}
				while (wheelDelta <= -120) {
					wheelDelta += 120
					onScrollDown()
				}
			}

			function onScrollUp() {
				if (plasmoid.configuration.clockMouseWheel === 'RunCommands') {
					executable.exec(plasmoid.configuration.clockMouseWheelUp)
				}
			}
			function onScrollDown() {
				if (plasmoid.configuration.clockMouseWheel === 'RunCommands') {
					executable.exec(plasmoid.configuration.clockMouseWheelDown)
				}
			}
		}
	}

	property Component popupComponent: PopupView {
		id: popup
		panelMode: root.inlinePanelMode

		Component.onCompleted: {
			logic.popup = popup
			if (panelMode) {
				updateToday()
				deferredUpdateUI()
			}
			// The fullRepresentation can be instantiated lazily (only on first open),
			// so the usual expanded-change handlers may never run for the initial show.
			// Trigger a weather refresh now so the meteogram has hourly data immediately.
			logic.updateWeather()
		}
		Component.onDestruction: {
			if (logic.popup === popup) {
				logic.popup = null
			}
		}

		eventModel: root.eventModel
		agendaModel: root.agendaModel
		isDesktopContainment: root.isDesktopContainment

		// If pin is enabled, we need to add some padding around the popup unless
		// * we're a desktop widget (no need)
		// * the timer widget is enabled since there's room in the top right
		property bool isPinVisible: {
			// plasmoid.location == PlasmaCore.Types.Floating when using plasmawindowed and when used as a desktop widget.
			return !panelMode && Plasmoid.location != PlasmaCore.Types.Floating // && plasmoid.configuration.widget_show_pin
		}
		padding: {
			if (isPinVisible && !(plasmoid.configuration.widgetShowTimer || plasmoid.configuration.widgetShowMeteogram)) {
				return pinButton.height
			} else {
				return 0
			}
		}

		property bool isExpanded: root.expanded
		onIsExpandedChanged: {
			logger.debug('isExpanded', isExpanded)
			if (isExpanded) {
				updateToday()
				logic.updateWeather()
			}
		}

		function updateToday() {
			setToday(timeModel.currentTime)
		}

		function setToday(d) {
			logger.debug('setToday', d)
			today = d
			// console.log(root.timezone, dataSource.data[root.timezone]["DateTime"])
			logger.debug('currentTime', timeModel.currentTime)
			monthViewDate = today
			selectedDate = today
			agendaModel.selectedEmptyDate = new Date(NaN)
			scrollToSelection()
		}

		Connections {
			target: timeModel
			function onDateChanged() {
				popup.updateToday()
				logger.debug('root.onDateChanged', timeModel.currentTime, popup.today)
			}
		}

		Binding {
			target: root
			property: "hideOnWindowDeactivate"
			value: !plasmoid.configuration.pin
		}

		// Allows the user to keep the calendar open for reference
		PlasmaComponents3.ToolButton {
			id: pinButton
			visible: isPinVisible
			anchors.right: parent.right
			width: Math.round(Kirigami.Units.gridUnit * 1.25)
			height: width
			checkable: true
			icon.name: "window-pin"
			checked: plasmoid.configuration.pin
			onCheckedChanged: plasmoid.configuration.pin = checked
		}

	}

	Plasmoid.backgroundHints: plasmoid.configuration.showBackground ? PlasmaCore.Types.StandardBackground : PlasmaCore.Types.NoBackground

	property bool isDesktopContainment: Plasmoid.formFactor === PlasmaCore.Types.Planar
	readonly property bool isVerticalPanel: Plasmoid.formFactor === PlasmaCore.Types.Vertical
	readonly property bool inlinePanelMode: isVerticalPanel && plasmoid.configuration.inlineCalendarInVerticalPanel
	onInlinePanelModeChanged: {
		if (!inlinePanelMode) releasePanelInput()
		agendaModel.selectedEmptyDate = new Date(NaN)
		Qt.callLater(function() {
			if (logic.popup) logic.popup.deferredUpdateUI()
		})
	}
	property int statusBeforePanelInput: PlasmaCore.Types.UnknownStatus
	property bool ownsPanelInput: false
	property Item panelInputEditor: null
	function calendarEditorForItem(item) {
		while (item) {
			if (item.isCalendarEditor) return item
			item = item.parent
		}
		return null
	}
	function editorHasOpenPopup(item) {
		if (item.popup && item.popup.visible) return true
		for (var child of item.children) {
			if (editorHasOpenPopup(child)) return true
		}
		return false
	}
	function checkPanelInput() {
		if (!ownsPanelInput) return
		var window = root.Window.window
		if (!window || !panelInputEditor || !panelInputEditor.active
			|| (calendarEditorForItem(window.activeFocusItem) !== panelInputEditor && !editorHasOpenPopup(panelInputEditor))) {
			releasePanelInput()
		}
	}
	function activatePanelInput(inputItem) {
		if (!inlinePanelMode) return
		panelInputEditor = calendarEditorForItem(inputItem)
		// Embedded panel fields also need the panel's Wayland keyboard interactivity.
		if (!ownsPanelInput) statusBeforePanelInput = Plasmoid.status
		ownsPanelInput = true
		Plasmoid.status = PlasmaCore.Types.AcceptingInputStatus
		inputItem.forceActiveFocus()
		Qt.callLater(function() {
			if (root.ownsPanelInput && root.Window.window) root.Window.window.requestActivate()
		})
	}
	function releasePanelInput() {
		if (ownsPanelInput && Plasmoid.status === PlasmaCore.Types.AcceptingInputStatus) {
			Plasmoid.status = statusBeforePanelInput
		}
		ownsPanelInput = false
		panelInputEditor = null
	}
	Connections {
		target: root.panelInputEditor
		function onActiveChanged() {
			if (root.panelInputEditor && !root.panelInputEditor.active) root.releasePanelInput()
		}
	}
	Connections {
		target: root.Window.window
		function onActiveChanged() {
			if (!root.Window.window.active) root.releasePanelInput()
		}
		function onActiveFocusItemChanged() {
			Qt.callLater(root.checkPanelInput)
		}
	}
	preferredRepresentation: isDesktopContainment || inlinePanelMode ? fullRepresentation : compactRepresentation
	compactRepresentation: clockComponent
	fullRepresentation: popupComponent

	// Same as the digitalclock applet; ClipboardMenu reads the current time itself.
	Plasmoid.contextualActions: [
		PlasmaCore.Action {
			id: clipboardAction
			text: i18nd("plasma_applet_org.kde.plasma.digitalclock", "Copy to Clipboard")
			icon.name: "edit-copy"
		}
	]

	Component.onCompleted: {
		DigitalClock.ClipboardMenu.setupMenu(clipboardAction)

		// plasmoid.action("configure").trigger()
	}

	// Timer {
	// 	interval: 400
	// 	running: true
	// 	onTriggered: {
	// 		plasmoid.expanded = true
	// 		root.plasmoid.fullRepresentationItem.Layout.minimumWidth = 1000
	// 		root.plasmoid.fullRepresentationItem.Layout.minimumHeight = 600
	// 	}
	// }
}
