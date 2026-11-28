// NootedRedOpt.hpp
// Companion optimization kext for NootedRed on macOS Tahoe (Darwin 25)

#pragma once

#include <Headers/kern_api.hpp>
#include <Headers/kern_patcher.hpp>
#include <IOKit/IOService.h>
#include <IOKit/pci/IOPCIDevice.h>

class NootedRedOpt final : public IOService {
    OSDeclareDefaultStructors(NootedRedOpt)

public:
    bool init(OSDictionary* dictionary = nullptr) override;
    void free() override;
    IOService* probe(IOService* provider, SInt32* score) override;
    bool start(IOService* provider) override;
    void stop(IOService* provider) override;
};

void nredOptProcessKext(void* user, KernelPatcher& patcher, size_t id, mach_vm_address_t slide, size_t size);
