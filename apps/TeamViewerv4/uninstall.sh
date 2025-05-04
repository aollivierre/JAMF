#!/bin/bash

# Stop TeamViewer services and processes

echo "Attempting to stop TeamViewer services..."

# Unload LaunchDaemons (requires sudo)
launchctl_daemons=$(launchctl list | grep com.teamviewer | awk '{print $3}')
if [ -n "$launchctl_daemons" ]; then
    for daemon in $launchctl_daemons; do
        echo "Stopping and unloading LaunchDaemon: $daemon"
        sudo launchctl unload -w /Library/LaunchDaemons/${daemon}.plist 2>/dev/null
        sudo rm -f /Library/LaunchDaemons/${daemon}.plist
    done
else
    echo "No relevant LaunchDaemons found."
fi

# Unload LaunchAgents (Might run as user, try unload first, then remove)
# Note: This is harder to do reliably for *all* users. Focusing on system-wide.
launchctl_agents=$(launchctl list | grep com.teamviewer | awk '{print $3}')
if [ -n "$launchctl_agents" ]; then
    for agent in $launchctl_agents; do
        # Try unloading from system domain first
        if [ -f "/Library/LaunchAgents/${agent}.plist" ]; then
             echo "Stopping and unloading LaunchAgent: $agent"
             sudo launchctl unload -w /Library/LaunchAgents/${agent}.plist 2>/dev/null
             sudo rm -f /Library/LaunchAgents/${agent}.plist
        fi
        # Could also try unloading for the current user, but less useful for MDM
        # current_user_id=$(id -u)
        # launchctl asuser "$current_user_id" launchctl unload "/Users/$(whoami)/Library/LaunchAgents/${agent}.plist" 2>/dev/null
        # rm -f "/Users/$(whoami)/Library/LaunchAgents/${agent}.plist"
    done
else
     echo "No relevant LaunchAgents found."
fi


# Kill the application process if running
echo "Killing TeamViewer processes..."
sudo pkill -f "TeamViewer" 2>/dev/null # Covers Host and potentially Full client if present
sleep 2

# Remove TeamViewer files

echo "Removing TeamViewer application and support files..."

# Application Bundle (requires sudo)
sudo rm -rf "/Applications/TeamViewerHost.app"
sudo rm -rf "/Applications/TeamViewer.app" # Attempt to remove full client too, just in case

# System-wide support files (requires sudo)
sudo rm -rf "/Library/Application Support/TeamViewer"
sudo rm -rf "/Library/Logs/TeamViewer"
sudo rm -rf "/Library/Preferences/com.teamviewer.teamviewer.preferences.plist" # Might vary slightly
sudo rm -rf "/Library/PrivilegedHelperTools/com.teamviewer.Helper"

# User-specific files (These are harder to clean for *all* users via MDM script)
# Consider if cleaning the current user is sufficient or if these should be skipped/handled differently
# echo "Removing user-specific files for current user (if any)..."
# rm -rf "~/Library/Application Support/TeamViewer"
# rm -rf "~/Library/Logs/TeamViewer"
# rm -rf "~/Library/Preferences/com.teamviewer.TeamViewer.plist"
# rm -rf "~/Library/Preferences/com.teamviewer.teamviewer.preferences.Machine.plist"
# rm -rf "~/Library/Preferences/com.teamviewer.teamviewer.preferences.plist"

# Forget the package receipt (requires sudo)

echo "Forgetting package receipt..."
pkg_id=$(pkgutil --pkgs | grep -i com.teamviewer.teamviewerhost)

if [ -n "$pkg_id" ]; then
    echo "Found package ID: $pkg_id. Forgetting..."
    sudo pkgutil --forget "$pkg_id"
else
    echo "TeamViewer Host package receipt not found."
fi

# Also try forgetting the full client receipt
# Use a loop in case multiple IDs are found
pkgutil --pkgs | grep -i com.teamviewer.teamviewer | grep -v host | while read -r pkg_id_full; do
    if [ -n "$pkg_id_full" ]; then
        echo "Found potential full client package ID: $pkg_id_full. Forgetting..."
        sudo pkgutil --forget "$pkg_id_full"
    fi
done

echo "TeamViewer uninstallation attempt completed."
exit 0 