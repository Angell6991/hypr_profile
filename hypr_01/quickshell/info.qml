import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Effects

// ==========================================
// VENTANA PRINCIPAL
// ==========================================

PanelWindow {
    id: root

    // ==========================================
    // ESTADOS Y VARIABLES
    // ==========================================

    // Controla si la Dynamic Island está expandida.
    property bool expanded: false

    // Almacena la fecha y hora actual.
    property var currentDate: new Date()

    // Métricas del sistema.
    property string cpuTemp: "󰻠  -- | 󱠇  --"
    property string ramUsage: "  --"

    // Estado de la batería INA219.
    property string batteryStatus: "--% | --"

    // ==========================================
    // CONFIGURACIÓN DE DIMENSIONES
    // ==========================================

    // Dimensiones de la isla contraída.
    property int collapsedWidth: 150
    property int collapsedHeight: 42

    // Dimensiones de la isla expandida.
    property int expandedWidth: 300
    property int expandedHeight: 155

    // Dimensiones del GIF.
    property int gifWidth: 120
    property int gifHeight: 130

    // ==========================================
    // ACTUALIZACIÓN DEL RELOJ
    // ==========================================

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            root.currentDate = new Date()
        }
    }

    // ==========================================
    // PROCESO DE MÉTRICAS DEL SISTEMA
    // ==========================================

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

                // Separa las líneas del script.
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

    // ==========================================
    // ACTUALIZACIÓN DE LAS MÉTRICAS DEL SISTEMA
    // ==========================================

    Timer {
        interval: 2000
        running: true
        repeat: true

        onTriggered: {

            // Evita ejecutar procesos simultáneos.
            if (!statsProcess.running) {
                statsProcess.running = true
            }
        }
    }

    // ==========================================
    // PROCESO DEL SENSOR INA219
    // ==========================================

    Process {
        id: batteryProcess

        // Ejecuta el script Python de la batería.
        command: [
            "python3",
            Quickshell.env("HOME") +
            "/.config/mako/scripts/INA219_Battery_RP5.py"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {

                // Recibe el porcentaje y estado de batería.
                const result = text.trim()

                // Actualiza la información.
                root.batteryStatus =
                    result || "--% | ERROR"
            }
        }
    }

    // ==========================================
    // ACTUALIZACIÓN DE LA BATERÍA
    // ==========================================

    Timer {
        interval: 3000
        running: true
        repeat: true

        onTriggered: {

            // Evita iniciar otra lectura si sigue ejecutándose.
            if (!batteryProcess.running) {
                batteryProcess.running = true
            }
        }
    }

    // ==========================================
    // CONFIGURACIÓN DE LA VENTANA
    // ==========================================

    // Posición superior.
    anchors {
        top: true
        left: true
        right: true
    }

    // Margen superior.
    margins.top: 0

    // Altura disponible para la isla expandida.
    implicitHeight: 190

    // Fondo transparente.
    color: "transparent"

    // Reserva espacio en Hyprland.
    exclusiveZone: 40

    // ==========================================
    // MÁSCARA DE INTERACCIÓN
    // ==========================================

    // IMPORTANTE:
    // Limita la región que recibe los clics
    // exclusivamente al área de la Dynamic Island.
    //
    // El resto de la ventana será transparente
    // a los eventos del ratón.
    //
    // La máscara sigue automáticamente el tamaño
    // de la isla cuando se expande o contrae.

    mask: Region {
        item: island
    }

    // ==========================================
    // CONTENEDOR PRINCIPAL
    // ==========================================

    Item {
        anchors.fill: parent

        // ==========================================
        // SOMBRA DE LA DYNAMIC ISLAND
        // ==========================================

        RectangularShadow {
            anchors.fill: island

            radius: island.radius

            blur: 25
            spread: 2

            offset: Qt.vector2d(0, 0)

            color: "#1e1e1e"

            cached: false
        }

        // ==========================================
        // DYNAMIC ISLAND
        // ==========================================

        Rectangle {
            id: island

            // Centrado horizontalmente.
            anchors.horizontalCenter: parent.horizontalCenter

            // Posición vertical.
            y: 10

            // Dimensiones según el estado.
            width: root.expanded
                   ? root.expandedWidth
                   : root.collapsedWidth

            height: root.expanded
                    ? root.expandedHeight
                    : root.collapsedHeight

            // Bordes redondeados.
            radius: root.expanded ? 24 : 25

            // Color de fondo.
            color: "#1e1e1e"

            // ==========================================
            // ANIMACIÓN DEL ANCHO
            // ==========================================

            Behavior on width {
                NumberAnimation {
                    duration: 350
                    easing.type: Easing.OutCubic
                }
            }

            // ==========================================
            // ANIMACIÓN DE LA ALTURA
            // ==========================================

            Behavior on height {
                NumberAnimation {
                    duration: 400
                    easing.type: Easing.OutCubic
                }
            }

            // ==========================================
            // ANIMACIÓN DE LOS BORDES
            // ==========================================

            Behavior on radius {
                NumberAnimation {
                    duration: 300
                    easing.type: Easing.OutCubic
                }
            }

            // ==========================================
            // CONTENIDO DE LA ISLA
            // ==========================================

            Column {
                anchors.centerIn: parent

                // Ancho interno.
                width: parent.width - 24

                // Separación entre elementos.
                spacing: root.expanded ? 5 : 0

                // ==========================================
                // RELOJ
                // ==========================================

                Text {
                    width: parent.width

                    // Hora en formato de 24 horas.
                    text: Qt.formatTime(
                        root.currentDate,
                        "HH:mm"
                    )

                    color: "#e1e1e1"

                    font.family: "Inconsolata Nerd Font"
                    font.pixelSize: 20
                    font.bold: true

                    horizontalAlignment: Text.AlignHCenter

                    // Oculta el reloj al expandir.
                    height: root.expanded ? 0 : implicitHeight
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

                // ==========================================
                // FECHA DENTRO DE RECTÁNGULO AZUL
                // ==========================================

                Rectangle {
                    // Anchura del rectángulo.
                    width: parent.width - 40

                    // Altura animada.
                    height: root.expanded ? 35 : 0

                    // Centrado horizontal.
                    anchors.horizontalCenter: parent.horizontalCenter

                    // Esquinas redondeadas.
                    radius: 10

                    // Color del rectángulo.
                    color: "#e2e2e2"

                    // Evita que el contenido sobresalga.
                    clip: true

                    // Aparece al expandir.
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

                    // Texto de la fecha.
                    Text {
                        anchors.fill: parent

                        // Fecha en español de Colombia.
                        text: root.currentDate.toLocaleDateString(
                            Qt.locale("es_CO"),
                            "󰃭 ddd d | MMM M | yyyy"
                        )

                        color: "#000000"

                        font.family: "Inconsolata Nerd Font"
                        font.pixelSize: 15
                        font.bold: true

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter

                        elide: Text.ElideRight
                    }
                }

                // ==========================================
                // FILA DE MÉTRICAS Y GIF
                // ==========================================

                Row {
                    width: parent.width

                    // Altura de la fila igual a la altura del GIF.
                    height: root.expanded ? root.gifHeight : 0

                    // Separación entre métricas y GIF.
                    spacing: 8

                    opacity: root.expanded ? 1 : 0
                    visible: root.expanded

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 350
                        }
                    }

                    // ==========================================
                    // COLUMNA DE MÉTRICAS
                    // ==========================================

                    Column {
                        // Espacio restante después del GIF.
                        width: parent.width - root.gifWidth - 8

                        height: parent.height

                        anchors.verticalCenter: parent.verticalCenter

                        topPadding: Math.max(
                            0,
                            (height - implicitHeight) / 2
                        )

                        spacing: 8

                        // CPU Y TEMPERATURA.
                        Text {
                            width: parent.width

                            text: root.cpuTemp

                            color: "#A0A0A0"

                            font.family: "Inconsolata Nerd Font"
                            font.pixelSize: 14
                            font.bold: true

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter

                            wrapMode: Text.WordWrap
                        }

                        // MEMORIA RAM.
                        Text {
                            width: parent.width

                            text: root.ramUsage

                            color: "#A0A0A0"

                            font.family: "Inconsolata Nerd Font"
                            font.pixelSize: 14
                            font.bold: true

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        // BATERÍA INA219.
                        Text {
                            width: parent.width

                            text: "󰂀 " + root.batteryStatus

                            color: "#00DAF0"

                            font.family: "Inconsolata Nerd Font"
                            font.pixelSize: 14
                            font.bold: true

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter

                            wrapMode: Text.WordWrap
                        }
                    }

                    // ==========================================
                    // RECUADRO DEL GIF
                    // ==========================================

                    Rectangle {
                        width: root.gifWidth
                        height: root.gifHeight

                        radius: 12

                        color: "#000000"

                        // GIF ANIMADO.
                        AnimatedImage {
                            anchors.fill: parent
                            anchors.margins: 4

                            source: "./adjutora.gif"

                            fillMode: Image.PreserveAspectFit

                            // Solo se reproduce al expandir.
                            playing: root.expanded

                            visible: root.expanded
                        }
                    }
                }
            }

            // ==========================================
            // INTERACCIÓN CON LA ISLA
            // ==========================================

            MouseArea {
                anchors.fill: parent

                cursorShape: Qt.PointingHandCursor

                // Expande o contrae la Dynamic Island.
                onClicked: {
                    root.expanded = !root.expanded
                }
            }
        }
    }
}

