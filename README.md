# Mouse Without Borders for legacy Intel Macs

Unofficial v0.1.0-beta based on [bketelsen/mwb](https://github.com/bketelsen/mwb). A Windows PC running Microsoft PowerToys controls the Mac mouse and keyboard. The Mac can accept a Windows-initiated connection or connect to Windows. No clipboard, file transfer or Mac-to-Windows control.

The receiver binary worked on one Intel Mac running Mojave 10.14. The generic launcher still needs testing on macOS. Other versions and multi-PC setups are unverified.

## Quick start

1. Extract the Intel release and open Terminal in its folder. Review the launcher and run `./Start.command`. Source users must build first.
2. Enter the Windows PC's LAN IPv4. Press Return for listen mode. Verify the suggested Mac IPv4 and the name Windows can resolve. Use the full LAN hostname if needed, for example `example-mac01.lan`.
3. Enter the existing PowerToys key at the hidden prompt. The launcher prompts each time and passes settings through a pipe. It saves no credentials.
4. When listening, select Connect in PowerToys Mouse Without Borders and enter the same name and key. Arrange the devices. For outbound mode choose `connect` instead and use Refresh connections on Windows.
5. On Mojave, check System Preferences → Security & Privacy → Privacy → Accessibility. If required, authorize the launching Terminal and reopen it. This grants input control to other programs run there too. Revoke access when finished. Test in a blank TextEdit window. Press Control-C to stop the receiver.

## Troubleshooting

- No incoming TCP message? Verify name resolution on Windows and both addresses. Listen mode binds TCP 15101 on the specified Mac address and checks the Windows source IP. Stop other listeners first.
- A handshake message means the Mac verified the peer. Check for the first heartbeat and first input in the log. If input arrives but has no effect, check Accessibility.
- The launcher expects a default PowerToys port and a name of up to 32 ASCII characters. Use a stable private network. Do not forward the port to the internet.

## Security and limitations

Use only on systems where permitted. Anyone with an accepted connection and the shared key can control your session. The binary is unsigned and uses an unsupported Go runtime. Review the code and build locally if unsure. Do not disable Gatekeeper. Keep logs, private addresses and keys out of issue reports.

## Build

Use Intel macOS, Go 1.20.14 and compatible Apple command line tools with a macOS SDK supporting Mojave. Dependencies are vendored. Run from the project root.

```sh
go test -mod=vendor ./internal/... ./cmd/...
CGO_ENABLED=1 MACOSX_DEPLOYMENT_TARGET=10.14 go build -mod=vendor -buildvcs=false -buildmode=pie -trimpath -ldflags='-s -w -linkmode=internal' -o mwb ./cmd/mwb
```

The beta binary was cross-compiled using Zig 0.13 and the 10.14 SDK. Native builds may differ. Changes include the Go 1.20 backport, listener mode, longer hostnames, first-event diagnostics and interactive setup. MIT license. See LICENSE and vendored notices.
