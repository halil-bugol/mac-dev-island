import Darwin
import Foundation

struct SystemSampler {
    func cpuLoad() -> Double {
        var load = [Double](repeating: 0, count: 3)
        guard getloadavg(&load, 3) > 0 else { return 0 }
        return min(max(load[0] / Double(ProcessInfo.processInfo.activeProcessorCount), 0), 1)
    }

    func memoryPressure() -> Double {
        let info = ProcessInfo.processInfo
        let used = Double(info.physicalMemory) - Double(info.physicalMemoryAvailable)
        guard info.physicalMemory > 0 else { return 0 }
        return min(max(used / Double(info.physicalMemory), 0), 1)
    }
}

private extension ProcessInfo {
    var physicalMemoryAvailable: UInt64 {
        var pageSize: vm_size_t = 0
        host_page_size(mach_host_self(), &pageSize)

        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)

        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }

        guard result == KERN_SUCCESS else { return 0 }
        let free = UInt64(stats.free_count + stats.inactive_count)
        return free * UInt64(pageSize)
    }
}
