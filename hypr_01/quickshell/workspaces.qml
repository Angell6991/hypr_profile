import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects

// ==========================================
// WIDGET DE WORKSPACES - PACMAN
// ==========================================

PanelWindow {
    id: root

    // ==========================================
    // ESTADOS Y VARIABLES
    // ==========================================

    // Cantidad de workspaces visibles.
    property int workspaceCount: 4

    // Desplazamiento vertical de la barra.
    // Positivo = sube.
    // Negativo = baja.
    property int pillOffsetY: 25

    // ==========================================
    // CONFIGURACIÓN DE LA VENTANA
    // ==========================================

    // Posición del widget en la parte inferior.
    anchors {
        bottom: true
        left: true
        right: true
    }

    // Margen de la ventana respecto al borde inferior.
    margins.bottom: 0

    // Altura disponible para el widget y su sombra.
    implicitHeight: 100 

    // Fondo transparente.
    color: "transparent"

    // No reserva espacio en Hyprland.
    exclusiveZone: 0

    // Capa de fondo desactivada.
    WlrLayershell.layer: WlrLayer.Background

    // ==========================================
    // CONTENEDOR PRINCIPAL
    // ==========================================

    Item {
        anchors.fill: parent

        // ==========================================
        // SOMBRA DEL WIDGET
        // ==========================================

        RectangularShadow {
            // Sigue automáticamente la posición y dimensiones
            // de la barra.
            anchors.fill: workspaceBar

            // Sigue el radio de las esquinas.
            radius: workspaceBar.radius

            // Intensidad del difuminado.
            blur: 20

            // Expansión de la sombra.
            spread: 5

            // Desplazamiento de la sombra.
            offset: Qt.vector2d(0, 0)

            // Color blanco.
            color: "#1e1e1e"

            // Desactiva la caché.
            cached: false
        }

        // ==========================================
        // BARRA DE WORKSPACES
        // ==========================================

        Rectangle {
            id: workspaceBar

            // Centrado horizontalmente.
            anchors.horizontalCenter: parent.horizontalCenter

            // Posición inferior con desplazamiento ajustable.
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.pillOffsetY

            // Ancho dinámico según los indicadores.
            width: workspaceRow.implicitWidth + 24

            // Altura de la barra.
            height: 42

            // Bordes redondeados.
            radius: 20

            // Color de fondo.
            color: "#1e1e1e"

            // ==========================================
            // FILA DE WORKSPACES
            // ==========================================

            Row {
                id: workspaceRow

                // Centrado dentro de la barra.
                anchors.centerIn: parent

                // Separación entre indicadores.
                spacing: 10

                // ==========================================
                // GENERACIÓN DE WORKSPACES
                // ==========================================

                Repeater {
                    model: root.workspaceCount

                    delegate: Rectangle {
                        id: workspaceItem

                        // Índice generado por el Repeater.
                        required property int index

                        // Identificador del workspace.
                        property int workspaceId: index + 1

                        // ==========================================
                        // INFORMACIÓN DEL WORKSPACE
                        // ==========================================

                        // Busca el workspace correspondiente.
                        property var workspace:
                            Hyprland.workspaces.values.find(
                                w => w.id === workspaceId
                            )

                        // Comprueba si es el workspace activo.
                        property bool isActive:
                            Hyprland.focusedWorkspace?.id === workspaceId

                        // Comprueba si tiene ventanas abiertas.
                        property bool hasWindows:
                            workspace
                            ? workspace.toplevels.values.length > 0
                            : false

                        // ==========================================
                        // DIMENSIONES Y APARIENCIA
                        // ==========================================

                        width: 30
                        height: 30

                        radius: 9

                        // Fondo transparente.
                        color: "transparent"

                        // ==========================================
                        // ICONOS PACMAN
                        // ==========================================

                        Text {
                            anchors.centerIn: parent

                            // Pacman  -> Workspace activo.
                            // Fantasma -> Workspace ocupado.
                            // Punto   -> Workspace vacío.

                            text: workspaceItem.isActive
                                  ? "󰮯"
                                  : workspaceItem.hasWindows
                                    ? "󰊠"
                                    : ""

                            // Tipografía Nerd Font.
                            font.family: "Inconsolata Nerd Font"

                            // Tamaño según el estado.
                            font.pixelSize: workspaceItem.isActive
                                               ? 20
                                               : workspaceItem.hasWindows
                                                 ? 20
                                                 : 15

                            // Color de los indicadores.
                            color: workspaceItem.isActive
                                   ? "#e2e2e2"
                                   : workspaceItem.hasWindows
                                     ? "#e1e1e1"
                                     : "#e1e1e1"

                            // ==========================================
                            // ANIMACIÓN DEL COLOR
                            // ==========================================

                            Behavior on color {
                                ColorAnimation {
                                    duration: 200
                                }
                            }

                            // ==========================================
                            // ANIMACIÓN DE ESCALA
                            // ==========================================

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.OutCubic
                                }
                            }

                            // Aumenta ligeramente Pacman cuando está activo.
                            scale: workspaceItem.isActive ? 1.1 : 1.0
                        }

                        // ==========================================
                        // INTERACCIÓN CON HYPRLAND
                        // ==========================================

                        MouseArea {
                            anchors.fill: parent

                            // Cursor de selección.
                            cursorShape: Qt.PointingHandCursor

                            // Cambia al workspace seleccionado.
                            onClicked: {
                                Hyprland.dispatch(
                                    "workspace " + workspaceItem.workspaceId
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

