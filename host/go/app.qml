Window {
  width: 390
  height: 844
  title: "MeUI iOS"

  MobileShell {
    id: shell
    title: "MeUI iOS"
    style: "ios"

    MobilePage {
      title: "MeUI iOS"
      label: "Home"
      icon: "grid"

      Panel {
        anchors.fill: parent
        color: "background"

        Label {
          x: 20
          y: 24
          text: "MeUI on iOS"
          font.pixelSize: 32
          font.weight: 700
          color: "text"
        }

        Label {
          x: 20
          y: 72
          text: "Host scaffold — not yet renderer-complete."
          font.pixelSize: 14
          color: "secondary"
        }
      }
    }
  }
}
