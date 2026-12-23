# Home Assistant App: Tailscale

![Supports aarch64 Architecture][aarch64-shield] ![Supports amd64 Architecture][amd64-shield]

Home Assistant no longer supports 32-bit systems (`armhf`, `armv7`, and `i386`), and they don't receive app updates.

This app (formerly known as an add-on) installs Tailscale, a zero-config VPN, enabling you to remotely access your Home Assistant system away from your home network.

This is an unofficial app, and usage of Tailscale is subject to their [Terms of Service](https://tailscale.com/terms).

For more information, see the [app documentation](https://github.com/hass-tailscale/hass-addons/blob/main/tailscale/DOCS.md) and the Tailscale [website](https://tailscale.com).

> [!TIP]
> If you are having issues starting/building the app after an update:
>
> 1. Wait 24 hours
> 2. Go to **Settings** > **Apps** > **Tailscale**, open the three-dot menu on the **Info** tab, and select **Rebuild**.
> 3. If the app still does not start, raise an [issue](https://github.com/hass-tailscale/hass-addons/issues).

[aarch64-shield]: https://img.shields.io/badge/aarch64-yes-green.svg
[amd64-shield]: https://img.shields.io/badge/amd64-yes-green.svg
