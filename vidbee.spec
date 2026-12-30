%global debug_package %{nil}
%global source_date_epoch_from_changelog 0
# Preserve upstream Electron binaries, rpaths and bundled tool payloads.
%global __os_install_post %{nil}
%global appdir /opt/VidBee
%global __requires_exclude ^libffmpeg[.]so[(]

Name:           vidbee
Version:        %{upstream_version}
Release:        1%{?dist}
Summary:        Download and transcribe media with VidBee
License:        MIT
URL:            https://vidbee.org/
Source0:        https://github.com/nexmoe/VidBee/releases/download/v%{version}/vidbee_%{version}_amd64.deb
Source1:        LICENSE
ExclusiveArch:  x86_64

BuildRequires:  binutils
BuildRequires:  desktop-file-utils
BuildRequires:  redhat-rpm-config
BuildRequires:  xz
BuildRequires:  zstd
AutoProv:       no
Requires:       libnotify
Requires:       libsecret
Requires:       xdg-utils
Recommends:     libappindicator-gtk3

%description
VidBee downloads and organizes video and audio, transcribes media locally,
and can summarize and translate transcripts with a configured AI provider.
This package redistributes the official VidBee Linux desktop build for Fedora.

%prep
%setup -c -T
ar x '%{SOURCE0}'
tar --no-same-owner --no-same-permissions -xf data.tar.*
readelf -h opt/VidBee/vidbee | grep -F 'Advanced Micro Devices X86-64'
cp -p '%{SOURCE1}' LICENSE

%build

%install
install -d '%{buildroot}/opt' '%{buildroot}%{_bindir}'
cp -a opt/VidBee '%{buildroot}/opt/'
chmod 4755 '%{buildroot}%{appdir}/chrome-sandbox'

# Disable the Debian updater and leave upgrades to DNF.
rm -f '%{buildroot}%{appdir}/resources/'{apparmor-profile,app-update.yml,package-type}
ln -sr "%{buildroot}%{appdir}/vidbee" "%{buildroot}%{_bindir}/vidbee"

install -Dm644 usr/share/applications/vidbee.desktop \
    '%{buildroot}%{_datadir}/applications/vidbee.desktop'
desktop-file-validate '%{buildroot}%{_datadir}/applications/vidbee.desktop'
install -Dm644 usr/share/icons/hicolor/512x512/apps/vidbee.png \
    '%{buildroot}%{_datadir}/icons/hicolor/512x512/apps/vidbee.png'

%files
%license LICENSE
%{appdir}
%{_bindir}/vidbee
%{_datadir}/applications/vidbee.desktop
%{_datadir}/icons/hicolor/512x512/apps/vidbee.png
