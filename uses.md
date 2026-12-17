---
layout: "page"
title: "What Do I Use?"
permalink: "/uses/"
page-id: uses
meta-description: "A page with the hardware and software that I use, as seen on uses.tech"
meta-robots: "noodp, noydir"
comments: true
date: 2026-12-17
---

*Last updated: December 2026*

### Inspiration

After seeing [a post by Jan-Lukas Else](https://jlelse.blog/micro/2020/01/things-i-use/) about them, I decided to join the [growing number](https://uses.tech) of folks who are sharing lists of _what they use_. Use the links below to jump to a specific section.

{:.text-center}
**[Hardware](#hardware) \| [Homelab](#homelab) \| [Phone](#phone) \| [Software & Dev](#software--dev)**

### Hardware

* **Main Desktop ("Sonata"):** Upgraded since 2020—now running an Intel Core i7-4790K, NVIDIA GeForce RTX 3060 (12 GB), and 32 GB RAM on Windows 11 Pro with dual 1080p displays.
* **Laptops:**
  * **Lenovo ThinkPad X13 Gen 4:** Primary work machine running Windows 11 with WSL (Debian) and Rancher Desktop, docked at home over USB-C.
  * **Lenovo ThinkPad T14s Gen 2:** Personal secondary laptop (a reliable eBay replacement for an earlier unit) with an Intel Core i7-1185G7 and 32 GB RAM running Windows 11.
  * **Lenovo ThinkPad T410:** Still sits nearby as a legacy Linux box running **Linux Mint 22.3 Cinnamon**.
* **Retired / Repurposed:** The old Windows media box ("Ambellina") was retired following a 20+ TB migration to the new server stack, and the Surface Book 1 ("Newo") is retired (though still kept around). The former work desktop ("Amory") has been repurposed as a secondary homelab node.
* **Gaming & Living Room:** An **Anbernic** retro handheld synced to the homelab via Syncthing, plus multiple **Onn 4K / Android TV** boxes running SmartTube and QuasiTV.

### Homelab

Since retiring the old single-box Windows setup, the homelab has grown into a clustered, self-hosted environment built around Proxmox, ZFS, and containerized media and utility stacks.

* **Compute & Storage Footprint:** Anchored by a rackmount **Dell PowerEdge R720** (dual-socket, 40 vCPUs, 384 GB RAM) paired with a secondary server node, a physical **Raspberry Pi 3B+** for out-of-band DNS, and a lightweight **Debian VPS** for external-facing services. Storage runs on multi-pool **ZFS** (20+ TB across dedicated media pools and RAIDZ1).
* **Platforms & Core Infrastructure:** Two-node **Proxmox VE 9.2** cluster running a mix of **LXC containers** and **Docker Compose** (on an Alpine Linux Docker host), backed up with **Proxmox Backup Server (PBS)**. Core networking relies on three synced **Pi-hole** resolvers (via `nebula-sync`) backed by **dnscrypt-proxy** for DNS-over-HTTPS, **Nginx Proxy Manager**, and self-hosted **WireGuard**.
* **Self-Hosted Media Stack:** **Plex** and **Jellyfin** running side-by-side with automated library organization and custom **FFmpeg** stream normalization. Monitored and customized with [Tracearr](https://tracearr.com/) (multi-server stream analytics), [Simposter](https://github.com/PJGitHub9/Simposter) (automated custom poster generation), and **QuasiTV** for virtual live channels.
* **Audio, Comics, Reading & Retro Gaming:** **Navidrome** (paired with **AudioMuse-AI** and fronted by **Feishin** / **Tempus**) alongside **Plexamp** for lossless FLAC libraries; **Kavita** for comics; **Audiobookshelf**; **Calibre-Web**; and [RomM](https://romm.app/) v5.0 for retro game library management and save syncing.
* **Daily-Use Self-Hosted Apps:** **Immich** (photo backup), **Vaultwarden** (passwords), **FreshRSS**, **Wallabag** (read-it-later), **Mealie** (recipes), **Ntfy** (self-hosted push alerts), **Gitea** (local Git), **BookStack** (documentation), **PrivateBin**, **Homepage**, and a self-hosted **RustDesk** relay.

### Phone

* **Device & Setup:** **Google Pixel 8** running stock Android with the **Pixel Launcher**—clean, up-to-date, and tracking beta Google Play Services.
* **Standout Utilities:**
  * [WG Tunnel](https://github.com/wgtunnel/android) — Automatically brings up the home WireGuard tunnel whenever leaving trusted Wi-Fi networks.
  * [Obtainium](https://obtainium.imranr.dev/) — Tracks and updates open-source Android APKs straight from GitHub/release pages.
  * **Ntfy** — Push notifications from homelab services and automation scripts.
  * **Plexamp**, **Tempus** & **YouTube Music** — Mobile playback across the self-hosted FLAC library and streaming discovery.
  * **Tasker** & **Sleep as Android** — Long-running Android automation and sleep tracking.

### Software & Dev

* **OS & Container Runtime:** **Windows 11 Pro** across desktop and primary laptops, paired with **WSL (Debian)** (tracking latest) and **Rancher Desktop** for Linux and container development.
* **Terminal & Shell:** **WezTerm** (using **FiraCode Nerd Font Mono**), running **PowerShell Core (`pwsh` 7.6+)** and **Bash** (`oh-my-bash` / **Starship**).
* **Editor, AI & Knowledge Base:** **VS Code** as primary editor (light themes on laptop panels), **Obsidian** for Markdown notes and knowledge bases, and custom AI workflows built in **Google AI Studio**—including [ScribeNode](https://scribenode.ai.studio) ([GitHub](https://github.com/WillPresley/scribenode-podcast-transcription/)), a vibe-coded podcast transcription app built to support work leadership/career development coursework.
* **Git, Infra & Automation:** **GitHub** (personal site migrated off Bitbucket, plus GitHub Actions CI/CD), **Codeberg**, and self-hosted **Gitea**; infrastructure-as-code with **Ansible / AWX**, **Puppet**, **Renovate Bot**, and **Jekyll** (for the personal site).
* **File & Package Management:** **Total Commander** (longtime daily driver), [Arke](https://github.com/Koimsurai/Arke/releases) (fast, Rust-based Windows file explorer), **Voidtools Everything** (1.5 beta), **WizTree**, **FreeFileSync**, and [UniGetUI](https://devolutions.net/unigetui/) for unified Windows package management.
* **Workspace & Remote Access:** **Ferdium** (unified messaging/web apps, replacing Wavebox), **RustDesk** (self-hosted, replacing AnyDesk), **DisplayFusion**, **Microsoft PowerToys**, and **Syncthing / SyncTrayzor**.
* **Music, Comics & Media Prep:** **Plexamp** (v5.0 beta), **Feishin**, and **YouTube Music** for listening; **ComicRack** + **ComicVine-Tagger** for local comic metadata; **FileBot**, **MKVToolNix**, **StaxRip**, **MusicBrainz Picard**, **Mp3tag**, [LRCGET](https://github.com/tranxuanthang/lrcget) (bulk-downloading synced `.lrc` lyrics), and **Heroic Games Launcher**.
* **Creative:** Largely moved off Creative Cloud in favor of **Krita**, **Inkscape**, and the **ArtCraft Suite**.
