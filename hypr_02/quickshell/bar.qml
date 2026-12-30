import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Effects

// ==================================================
// PANEL SUPERIOR UNIFICADO
// DYNAMIC ISLAND + PACMAN WORKSPACES + CLOCK
// ==================================================

PanelWindow {
    id: root

    // ==================================================
    // CONFIGURACIÓN GENERAL
    // ==================================================

    // Número de workspaces visibles.
    property int workspaceCount: 4

    // Desplazamiento vertical de los elementos.
    property int pillOffsetY: 12

    // Margen derecho del reloj.
    property int clockOffsetX: 15

    // Distancia entre la isla y los workspaces.
    property int islandSpacing: 710

    // ==================================================
    // PALETA DE COLORES
    // ==================================================

    property color backgroundColor: "#09101D"
    property color accentColor: "#B8B8FF"
    property color shadowColor: "#191D2D"
    property color secondaryColor: "#B8B8FF"

    // ==================================================
    // ESTADOS DE LA DYNAMIC ISLAND
    // ==================================================

    // Controla la expansión de la isla.
    property bool expanded: false

    // Fecha y hora actual.
    property var currentDate: new Date()

    // Métricas del sistema.
    property string cpuTemp: "󰻠  -- | 󱠇  --"
    property string ramUsage: "  --"

    // Estado de batería INA219.
    property string batteryStatus: "--% | --"

    // ==================================================
    // DIMENSIONES DE LA DYNAMIC ISLAND
    // ==================================================

    // Dimensiones contraídas.
    property int collapsedWidth: 150
    property int collapsedHeight: 42

    // Dimensiones expandidas.
    property int expandedWidth: 300
    property int expandedHeight: 155

    // Dimensiones del GIF.
    property int gifWidth: 120
    property int gifHeight: 130

    // ==================================================
    // CONFIGURACIÓN DE LA VENTANA
    // ==================================================

    anchors {
        top: true
        left: true
        right: true
    }

    margins.top: 0

    // Altura física de dibujo.
    // Permite mostrar la isla expandida sin recortarla.
    implicitHeight: 190

    // Fondo transparente.
    color: "transparent"

    // Hyprland reserva únicamente 60 píxeles.
    // No cambia al expandirse la Dynamic Island.
    exclusiveZone: 60

    // Panel por encima de las ventanas normales.
    WlrLayershell.layer: WlrLayer.Top

    // ==================================================
    // MÁSCARA DE INTERACCIÓN
    // ==================================================

    // Solo los elementos indicados reciben clics.
    // El resto de la superficie permite interactuar
    // con las aplicaciones inferiores.

    mask: Region {
        Region {
            item: island
        }

        Region {
            item: workspaceBar
        }

        Region {
            item: clockBar
        }
    }

    // ==================================================
    // RELOJ DEL SISTEMA
    // ==================================================

    SystemClock {
        id: clock

        precision: SystemClock.Seconds
    }

    // ==================================================
    // ACTUALIZACIÓN DE LA FECHA
    // ==================================================

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            root.currentDate = new Date()
        }
    }

    // ==================================================
    // PROCESO DE MÉTRICAS DEL SISTEMA
    // ==================================================

    Process {
        id: statsProcess

        command: [
            "bash",
            Quickshell.env("HOME") +
            "/.config/mako/scripts/info_system_rp5.sh"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {

                // Separa la información por líneas.
                const lines = text.trim().split("\n")

                // CPU y temperatura.
                root.cpuTemp =
                    lines[0] || "󰻠  -- | 󱠇  --"

                // Memoria RAM.
                root.ramUsage =
                    lines[1] || "  --"
            }
        }
    }

    // ==================================================
    // ACTUALIZACIÓN DE MÉTRICAS
    // ==================================================

    Timer {
        interval: 2000
        running: true
        repeat: true

        onTriggered: {

            // Evita procesos simultáneos.
            if (!statsProcess.running) {
                statsProcess.running = true
            }
        }
    }

    // ==================================================
    // PROCESO DEL SENSOR INA219
    // ==================================================

    Process {
        id: batteryProcess

        command: [
            "python3",
            Quickshell.env("HOME") +
            "/.config/mako/scripts/INA219_Battery_RP5.py"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {

                const result = text.trim()

                root.batteryStatus =
                    result || "--% | ERROR"
            }
        }
    }

    // ==================================================
    // ACTUALIZACIÓN DE BATERÍA
    // ==================================================

    Timer {
        interval: 3000
        running: true
        repeat: true

        onTriggered: {

            // Evita lecturas simultáneas.
            if (!batteryProcess.running) {
                batteryProcess.running = true
            }
        }
    }

    // ==================================================
    // CONTENEDOR PRINCIPAL
    // ==================================================

    Item {
        id: mainContainer

        anchors.fill: parent

        // ==================================================
        // DYNAMIC ISLAND
        // ==================================================

        Item {
            id: islandContainer

            // Posición horizontal calculada.
            // Se utiliza siempre el ancho contraído
            // para evitar que la isla se desplace
            // al cambiar de tamaño.

            x: workspaceContainer.x
               - root.islandSpacing
               - root.collapsedWidth

            anchors.top: parent.top
            anchors.topMargin: 10

            // El contenedor crece hacia la derecha.
            width: root.expanded
                   ? root.expandedWidth
                   : root.collapsedWidth

            height: root.expanded
                    ? root.expandedHeight
                    : root.collapsedHeight

            // ==================================================
            // SOMBRA DE LA ISLA
            // ==================================================

            RectangularShadow {
                anchors.fill: island

                radius: island.radius

                blur: 15
                spread: 1

                offset: Qt.vector2d(0, 0)

                color: root.shadowColor

                cached: false
            }

            // ==================================================
            // CUERPO DE LA DYNAMIC ISLAND
            // ==================================================

            Rectangle {
                id: island

                // El borde izquierdo permanece fijo.
                x: 0
                y: 0

                // Expansión hacia la derecha.
                width: root.expanded
                       ? root.expandedWidth
                       : root.collapsedWidth

                height: root.expanded
                        ? root.expandedHeight
                        : root.collapsedHeight

                radius: 9

                color: root.backgroundColor

                // Borde únicamente contraída.
                border.width: root.expanded ? 0 : 1
                border.color: root.accentColor

                // ==================================================
                // ANIMACIÓN DEL ANCHO
                // ==================================================

                Behavior on width {
                    NumberAnimation {
                        duration: 350
                        easing.type: Easing.OutCubic
                    }
                }

                // ==================================================
                // ANIMACIÓN DE LA ALTURA
                // ==================================================

                Behavior on height {
                    NumberAnimation {
                        duration: 400
                        easing.type: Easing.OutCubic
                    }
                }

                // ==================================================
                // CONTENIDO DE LA ISLA
                // ==================================================

                Column {
                    anchors.centerIn: parent

                    width: parent.width - 24

                    spacing: root.expanded ? 5 : 0

                    // ==================================================
                    // FRASE PRINCIPAL LINUX
                    // ==================================================

                    Text {
                        width: parent.width

                        text: " linux 󰣇 "

                        color: root.accentColor

                        font.family: "GohuFont 11 Nerd Font"
                        font.pixelSize: 20

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter

                        // Desaparece al expandir.
                        height: root.expanded
                                ? 0
                                : implicitHeight

                        opacity: root.expanded ? 0 : 1

                        clip: true

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                            }
                        }

                        Behavior on height {
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    // ==================================================
                    // FECHA
                    // ==================================================

                    Rectangle {
                        width: parent.width - 40

                        height: root.expanded ? 35 : 0

                        anchors.horizontalCenter: parent.horizontalCenter

                        radius: 8

                        color: root.secondaryColor

                        border.width: 1
                        border.color: root.accentColor

                        clip: true

                        opacity: root.expanded ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 250
                            }
                        }

                        Behavior on height {
                            NumberAnimation {
                                duration: 350
                                easing.type: Easing.OutCubic
                            }
                        }

                        Text {
                            anchors.fill: parent

                            // Fecha en español de Colombia.
                            text: root.currentDate.toLocaleDateString(
                                Qt.locale("es_CO"),
                                "󰃭 ddd d | MMM M | yyyy"
                            )

                            color: root.backgroundColor

                            font.family: "GohuFont 11 Nerd Font"
                            font.pixelSize: 14

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter

                            elide: Text.ElideRight
                        }
                    }

                    // ==================================================
                    // FILA DE MÉTRICAS Y GIF
                    // ==================================================

                    Row {
                        width: parent.width

                        height: root.expanded
                                ? root.gifHeight
                                : 0

                        spacing: 8

                        opacity: root.expanded ? 1 : 0

                        visible: root.expanded

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 350
                            }
                        }

                        // ==================================================
                        // COLUMNA DE MÉTRICAS
                        // ==================================================

                        Column {
                            // Ancho disponible después del GIF.
                            width: parent.width -
                                   root.gifWidth - 8

                            // Ocupa toda la altura de la fila.
                            height: parent.height

                            // Centrado vertical del conjunto.
                            // La posición se calcula según la altura
                            // real que ocupan los tres indicadores.

                            y: (parent.height - implicitHeight) / 2

                            spacing: 8

                            // CPU Y TEMPERATURA.

                            Text {
                                width: parent.width

                                text: root.cpuTemp

                                color: root.accentColor

                                font.family: "GohuFont 11 Nerd Font"
                                font.pixelSize: 14

                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter

                                wrapMode: Text.WordWrap
                            }

                            // MEMORIA RAM.

                            Text {
                                width: parent.width

                                text: root.ramUsage

                                color: root.secondaryColor

                                opacity: 0.75

                                font.family: "GohuFont 11 Nerd Font"
                                font.pixelSize: 14

                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            // BATERÍA INA219.

                            Text {
                                width: parent.width

                                text: "󰂀 " + root.batteryStatus

                                color: root.accentColor

                                opacity: 0.9

                                font.family: "GohuFont 11 Nerd Font"
                                font.pixelSize: 14

                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter

                                wrapMode: Text.WordWrap
                            }
                        }

                        // ==================================================
                        // RECUADRO DEL GIF
                        // ==================================================

                        Rectangle {
                            width: root.gifWidth
                            height: root.gifHeight

                            radius: 8

                            color: "#1A1A1A"

                            border.width: 1
                            border.color: root.accentColor

                            clip: true

                            // GIF ANIMADO.

                            AnimatedImage {
                                anchors.fill: parent

                                anchors.margins: 4

                                source: "./skull.gif"

                                fillMode: Image.PreserveAspectFit

                                // Solo se reproduce expandido.
                                playing: root.expanded

                                visible: root.expanded
                            }
                        }
                    }
                }

                // ==================================================
                // INTERACCIÓN DE LA DYNAMIC ISLAND
                // ==================================================

                MouseArea {
                    anchors.fill: parent

                    cursorShape: Qt.PointingHandCursor

                    // Expande o contrae la isla.
                    onClicked: {
                        root.expanded = !root.expanded
                    }
                }
            }
        }

        // ==================================================
        // WORKSPACES PAC-MAN
        // ==================================================

        Item {
            id: workspaceContainer

            // Centrado horizontalmente.
            anchors.horizontalCenter: parent.horizontalCenter

            anchors.top: parent.top
            anchors.topMargin: root.pillOffsetY

            width: workspaceBar.width
            height: workspaceBar.height

            // ==================================================
            // SOMBRA DE WORKSPACES
            // ==================================================

            RectangularShadow {
                anchors.fill: workspaceBar

                radius: workspaceBar.radius

                blur: 15
                spread: 1

                offset: Qt.vector2d(0, 0)

                color: root.shadowColor

                cached: false

                z: 0
            }

            // ==================================================
            // BARRA DE WORKSPACES
            // ==================================================

            Rectangle {
                id: workspaceBar

                anchors.top: parent.top
                anchors.left: parent.left

                width: workspaceRow.implicitWidth + 24

                height: 40

                radius: 8

                color: root.backgroundColor

                border.width: 1
                border.color: root.accentColor

                z: 1

                // ==================================================
                // FILA DE WORKSPACES
                // ==================================================

                Row {
                    id: workspaceRow

                    anchors.centerIn: parent

                    spacing: 5

                    // GENERACIÓN DE WORKSPACES.

                    Repeater {
                        model: root.workspaceCount

                        delegate: Rectangle {
                            id: workspaceItem

                            required property int index

                            property int workspaceId: index + 1

                            // ==================================================
                            // INFORMACIÓN DEL WORKSPACE
                            // ==================================================

                            property var workspace:
                                Hyprland.workspaces.values.find(
                                    w => w.id === workspaceId
                                )

                            // Comprueba si está activo.
                            property bool isActive:
                                Hyprland.focusedWorkspace?.id === workspaceId

                            // Comprueba si tiene ventanas.
                            property bool hasWindows:
                                workspace
                                ? workspace.toplevels.values.length > 0
                                : false

                            // ==================================================
                            // DIMENSIONES
                            // ==================================================

                            width: 30
                            height: 30

                            radius: 9

                            color: "transparent"

                            // ==================================================
                            // ICONOS PAC-MAN
                            // ==================================================

                            Text {
                                anchors.centerIn: parent

                                // Pac-Man: activo.
                                // Fantasma: ocupado.
                                // Punto: vacío.

                                text: workspaceItem.isActive
                                      ? "󰯉"
                                      : workspaceItem.hasWindows
                                        ? "󰍳"
                                        : ""

                                font.family: "Inconsolata Nerd Font"

                                font.pixelSize:
                                    workspaceItem.isActive ? 20 :
                                    workspaceItem.hasWindows ? 20 : 13

                                color: root.accentColor

                                opacity:
                                    workspaceItem.isActive ? 1.0 :
                                    workspaceItem.hasWindows ? 0.85 : 0.4

                                // Animación de opacidad.
                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 200
                                    }
                                }

                                // Animación de escala.
                                Behavior on scale {
                                    NumberAnimation {
                                        duration: 200
                                        easing.type: Easing.OutCubic
                                    }
                                }

                                scale: workspaceItem.isActive ? 1.1 : 1.0
                            }

                            // ==================================================
                            // INTERACCIÓN CON HYPRLAND
                            // ==================================================

                            MouseArea {
                                anchors.fill: parent

                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    Hyprland.dispatch(
                                        "workspace " +
                                        workspaceItem.workspaceId
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }

        // ==================================================
        // RELOJ DIGITAL
        // ==================================================

        Item {
            id: clockContainer

            // Posición superior derecha.
            anchors.right: parent.right

            anchors.top: parent.top

            anchors.topMargin: root.pillOffsetY

            anchors.rightMargin: root.clockOffsetX

            width: clockBar.width
            height: clockBar.height

            // ==================================================
            // SOMBRA DEL RELOJ
            // ==================================================

            RectangularShadow {
                anchors.fill: clockBar

                radius: clockBar.radius

                blur: 15
                spread: 1

                offset: Qt.vector2d(0, 0)

                color: root.shadowColor

                cached: false

                z: 0
            }

            // ==================================================
            // BARRA DEL RELOJ
            // ==================================================

            Rectangle {
                id: clockBar

                anchors.top: parent.top
                anchors.left: parent.left

                width: 120
                height: 40

                radius: 8

                color: root.backgroundColor

                border.width: 1
                border.color: root.accentColor

                z: 1

                // ==================================================
                // CONTENIDO DEL RELOJ
                // ==================================================

                Row {
                    anchors.centerIn: parent

                    spacing: 7

                    // ICONO DEL RELOJ.

                    Text {
                        text: "󰥔"

                        font.family: "GohuFont 11 Nerd Font"
                        font.pixelSize: 17

                        color: root.accentColor

                        anchors.verticalCenter: parent.verticalCenter
                    }

                    // HORA DIGITAL.

                    Text {
                        id: clockText

                        text: Qt.formatDateTime(
                            clock.date,
                            "HH:mm"
                        )

                        font.family: "GohuFont 11 Nerd Font"

                        font.pixelSize: 16

                        color: root.accentColor

                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

    // ==================================================
    // FIN DEL CONTENEDOR PRINCIPAL
    // ==================================================

    }
}

