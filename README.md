# Pingfy

Pingfy runs a continuous ping from the macOS menu bar. Click the waveform icon, enter an IP address or hostname, and press **OK**. The panel closes. Hover over the icon to see the latest line of output, updated live while your pointer stays there.

```text
64 bytes from 8.8.8.8: icmp_seq=16675 ttl=117 time=8278.580 ms
```

Pingfy displays output from the built-in `ping` and `ping6` commands, including any errors and timeouts they report. It accepts IPv4 and IPv6 addresses and hostnames such as `localhost` or `dns.google`. It saves the last destination on your Mac and resumes monitoring it when you reopen the app. Pingfy does not collect telemetry. The app interface is currently in Brazilian Portuguese.

## Install from a GitHub release

Pingfy requires macOS 13 Ventura or later. The universal ZIP works on both Apple silicon and Intel Macs.

1. Download `Pingfy-macOS.zip` from the **Releases** section of this repository.
2. Unzip the archive, drag **Pingfy.app** into **Applications**, and open it from Finder.
3. Look for the waveform icon in the menu bar near the clock.

Release builds are ad hoc signed and are not notarized by Apple. If macOS blocks the downloaded app, you can build it locally using the steps below. [Apple’s guide to opening apps safely](https://support.apple.com/en-us/102445)

## Build and run

Install Xcode 15 or later, or install the Command Line Tools by running `xcode-select --install`. Open Terminal in your local copy of this repository and run the following commands.

```bash
bash scripts/build.sh
open dist/Pingfy.app
```

To install the app, quit Pingfy from its menu bar panel, move `dist/Pingfy.app` into **Applications**, and open the installed copy.

### Launch at login

Once Pingfy is in **Applications**, click its menu bar icon and select the login checkbox. If macOS asks for approval, use the button below the checkbox to review the login item in **System Settings**. The next time you log in, Pingfy starts in the background and resumes pinging the last saved destination. Clear the checkbox to turn this off. [Apple’s Service Management documentation](https://developer.apple.com/documentation/servicemanagement/smappservice)

If macOS prompts for local network access when you ping a device on your network, allow Pingfy under **System Settings → Privacy & Security → Local Network**.

## Development

Open `Package.swift` in Xcode or use Swift Package Manager from Terminal.

```bash
swift test
bash scripts/build.sh --universal --zip
```

The universal build requires the full Xcode installation and produces `dist/Pingfy.app` and `dist/Pingfy-macOS.zip`. Use the packaged app to test launch at login.

### Publish a release

GitHub Actions runs the tests and builds the ZIP on pushes to `main` and on pull requests. To publish a release, push a tag in the `vX.Y.Z` format. The workflow sets the app version from the tag and attaches the ZIP to the corresponding GitHub release.

```bash
git tag v0.1.0
git push origin v0.1.0
```

[MIT License](LICENSE)
