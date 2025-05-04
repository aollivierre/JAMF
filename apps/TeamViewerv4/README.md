# TeamViewer Host Deployment for macOS via Jamf Pro

This folder contains the necessary files and scripts to deploy a customized TeamViewer Host client to macOS devices using Jamf Pro, enabling unattended access.

## Files Included

1.  **`TeamViewer_Host-idche26pyq.pkg`**:
    *   The macOS installer package for TeamViewer Host.
    *   **Important:** This specific PKG file has the custom **Configuration ID `he26pyq`** embedded in its filename. This ID applies specific branding and settings defined in the TeamViewer Management Console during installation. **Do not rename this file** without understanding the implications.

2.  **`Install.sh`**:
    *   A bash script designed to be run *after* the PKG installation via Jamf Pro.
    *   It verifies the installation location (`/Applications/TeamViewerHost.app`).
    *   It runs the `TeamViewer_Assignment` helper tool using the specific `-assignment_id` associated with the `he26pyq` configuration. This links the installed client to the correct account/group in the TeamViewer Management Console.
    *   **Note:** This script *relies on the TeamViewer Console configuration* (policies/group permissions associated with `he26pyq`) to enable Easy Access (unattended access). It does *not* explicitly enable it via script flags.

3.  **`uninstall.sh`**:
    *   A bash script to attempt a silent removal of TeamViewer Host.
    *   It stops services, kills processes, removes application/support files, and forgets the package receipts using `pkgutil`.
    *   Can be deployed via a separate Jamf Pro policy for uninstallation.

## Prerequisites for Jamf Pro Deployment

*   Access to Jamf Pro with permissions to upload packages, scripts, and create/deploy policies and configuration profiles.
*   Ability to create and deploy macOS Configuration Profiles, specifically for **Privacy Preferences Policy Control (PPPC)**.
*   Confirmation that **Easy Access (Unattended Access)** is correctly configured within the TeamViewer Management Console for the account/group associated with the `he26pyq` configuration ID.

## Deployment Steps via Jamf Pro

1.  **Upload Package:**
    *   Log in to Jamf Pro.
    *   Navigate to **Settings** -> **Computer Management** -> **Packages**.
    *   Upload the `TeamViewer_Host-idche26pyq.pkg` file.

2.  **Upload Scripts:**
    *   Navigate to **Settings** -> **Computer Management** -> **Scripts**.
    *   Upload `Install.sh`. Give it a descriptive name (e.g., "TeamViewer Host - Assign Configuration").
    *   Upload `uninstall.sh`. Give it a descriptive name (e.g., "TeamViewer Host - Uninstall").

3.  **Create PPPC Configuration Profile (CRITICAL):**
    *   This step is **essential** for silent operation and unattended access without user prompts.
    *   Navigate to **Computers** -> **Configuration Profiles**.
    *   Create a new profile.
    *   Configure a **Privacy Preferences Policy Control** payload.
    *   Add TeamViewer Host (`com.teamviewer.teamviewerhost`) and grant necessary permissions:
        *   **Accessibility**: Allowed
        *   **Full Disk Access**: Allowed
        *   **Screen Recording**: Allowed
    *   Define the **Scope** for this profile to target the same devices as the installation policy.

4.  **Create Installation Policy:**
    *   Navigate to **Computers** -> **Policies**.
    *   Create a new policy.
    *   Configure the **General** payload (Trigger, Execution Frequency, etc.).
    *   Configure the **Scope** for target devices.
    *   Add the **Packages** payload:
        *   Select the uploaded `TeamViewer_Host-idche26pyq.pkg`. Ensure the action is set to "Install".
    *   Add the **Scripts** payload:
        *   Select the uploaded "TeamViewer Host - Assign Configuration" script (`Install.sh`).
        *   Ensure the script priority is set to **"After"** so it runs after the package installation.
    *   Save the policy.

5.  **Create Uninstallation Policy (Optional):**
    *   Create a new policy.
    *   Configure General payload and Scope.
    *   Add the **Scripts** payload:
        *   Select the uploaded "TeamViewer Host - Uninstall" script (`uninstall.sh`).
        *   Set priority to "At Trigger".
    *   Save the policy. This policy can be triggered manually, via Self Service, or by making it available offline if needed.

## Important Considerations

*   **Configuration ID:** The branding and initial settings are applied because the `he26pyq` ID is part of the PKG filename.
*   **Easy Access:** Unattended access functionality depends entirely on the permissions configured **within the TeamViewer Management Console** for the account managing devices assigned with the `he26pyq` ID. The `Install.sh` script only performs the assignment link.
*   **PPPC Profile:** Failure to deploy the PPPC profile will likely result in user prompts for permissions on the target macOS devices, defeating the purpose of a silent deployment.
*   **Testing:** Always test deployment policies (Install, Uninstall, PPPC) on a small group of pilot devices before rolling out broadly.
*   **Updates:** Future TeamViewer updates might require similar steps (uploading a new PKG, potentially updating scripts if assignment methods change). 