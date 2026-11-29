// Dispatches cleanup of integration owned by this executable without touching another installation.

using EarConvert.Platform.Linux;
using EarConvert.Platform.MacOS;
using EarConvert.Platform.Windows;

namespace EarConvert.App.Services;

internal static class PortableIntegrationCleanup
{
    internal static bool HasOwnedEntries(string executable) => OperatingSystem.IsWindows()
        ? PortableIntegration.HasOwnedEntries(executable)
        : OperatingSystem.IsLinux() ? LinuxPortableIntegration.Current.HasOwnedEntries(executable)
        : OperatingSystem.IsMacOS() && MacOSPortableIntegration.Current.HasOwnedEntries(executable);

    internal static Task RemoveOwnedEntriesAsync(string executable)
    {
        if (OperatingSystem.IsWindows()) return PortableIntegration.RemoveOwnedEntriesAsync(executable);
        if (OperatingSystem.IsLinux()) LinuxPortableIntegration.Current.RemoveOwnedEntries(executable);
        if (OperatingSystem.IsMacOS()) MacOSPortableIntegration.Current.RemoveOwnedEntries(executable);
        return Task.CompletedTask;
    }
}
