import Quickshell.Io

// A program that ends with Pole, however Pole ends: the kernel sends it SIGTERM
// when its parent dies, even in a crash. Quickshell alone leaves it running.
Process {
    property list<string> program

    command: ["setpriv", "--pdeathsig", "TERM", "--"].concat(program)
}
