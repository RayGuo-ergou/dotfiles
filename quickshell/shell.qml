//@ pragma UseQApplication
import Quickshell

Scope {
    Variants {
        model: Quickshell.screens

        Bar {
            required property ShellScreen modelData

            targetScreen: modelData
        }
    }
}
