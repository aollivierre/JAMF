#!/bin/bash

# Get the directory where the script is located
scriptPath="$(dirname "$0")"

# Resolve paths for PKG file
pkgPath="$scriptPath/TeamViewer_Host-idche26pyq.pkg"

# Verify PKG file exists
if [ ! -f "$pkgPath" ]; then
    echo "ERROR: TeamViewer PKG file not found at: $pkgPath"
    exit 1
fi

# Install TeamViewer
sudo installer -pkg "$pkgPath" -target /

# Wait for installation to complete
sleep 30

# TeamViewer application path
teamViewerApp="/Applications/TeamViewerHost.app"

# Check if TeamViewer app exists
if [ -d "$teamViewerApp" ]; then
    # Run TeamViewer assignment command using the helper tool
    assignmentHelper="$teamViewerApp/Contents/Helpers/TeamViewer_Assignment"
    assignmentID="0001CoABChCvkFLwKQIR8KKy75_ctzSiEigIACAAAgAJANf5qWGdSYz_v_w7_5EUuHdH71sBZfSzW69znu9DrZBqGkAV2daKKSzRGWC0lLLwker2sIdDkbPUSgjin4JuRKgyhj04H8KQu3mD0dUGRAB4xdh6WGyxdj2ZXKi5aWJSF239IAEQtMnwjAw="
    
    if [ -f "$assignmentHelper" ]; then
        echo "Attempting assignment using helper tool (Easy Access determined by module policy)..."
        sudo "$assignmentHelper" -assignment_id "$assignmentID"
        
        if [ $? -eq 0 ]; then
            echo "Assignment command executed successfully (check TeamViewer console for result)."
        else
            echo "ERROR: Assignment command failed with exit code $?"
            # Decide if this should be a fatal error for the script
            # exit 1 
        fi
    else
        echo "ERROR: TeamViewer Assignment helper tool not found at $assignmentHelper"
        exit 1
    fi
else
    echo "ERROR: TeamViewer application not found at expected location: $teamViewerApp"
    exit 1
fi

echo "TeamViewer installation completed successfully"
exit 0