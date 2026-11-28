-- xmake.lua for NootedRedOpt (builds NootedRedOpt.kext with Lilu + MacKernelSDK)
add_rules("mode.debug", "mode.release")

local function find_lilu_root()
    local candidates = {
        "Lilu/Lilu",
        "Lilu",
        "../Lilu/Lilu",
        "../Lilu",
        "build/Lilu/Lilu",
        "build/Lilu",
    }
    for _, dir in ipairs(candidates) do
        if os.isfile(path.join(dir, "Headers", "kern_api.hpp")) then
            return dir
        end
    end
    for _, match in ipairs(os.files("**/Headers/kern_api.hpp")) do
        return path.directory(path.directory(match))
    end
    return nil
end

local function find_sdk_headers(lroot)
    local candidates = {
        "MacKernelSDK/Headers",
        "MacKernelSDK",
        "Lilu/MacKernelSDK/Headers",
        "Lilu/MacKernelSDK",
        "../MacKernelSDK/Headers",
        "../Lilu/MacKernelSDK/Headers",
        "build/MacKernelSDK/Headers",
    }
    if lroot ~= nil then
        table.insert(candidates, path.join(lroot, "MacKernelSDK", "Headers"))
        table.insert(candidates, path.join(path.directory(lroot), "MacKernelSDK", "Headers"))
    end
    for _, dir in ipairs(candidates) do
        if os.isdir(dir) and (os.isdir(path.join(dir, "IOKit")) or os.isdir(path.join(dir, "kern")) or os.isfile(path.join(dir, "kern", "assert.h"))) then
            return dir
        end
    end
    for _, match in ipairs(os.files("**/IOKit/IOService.h")) do
        return path.directory(path.directory(match))
    end
    for _, match in ipairs(os.files("**/kern/assert.h")) do
        return path.directory(path.directory(match))
    end
    return nil
end

target("NootedRedOpt")
    set_kind("binary")
    set_plat("macosx")
    set_arch("x86_64")
    set_toolchains("xcode")
    add_defines("MODULE_VERSION=1.0.0", "PRODUCT_NAME=NootedRedOpt")
    on_load(function (target)
        local lroot = find_lilu_root()
        local sdk_inc = find_sdk_headers(lroot)

        target:add("includedirs", "NootedRedOpt")

        if lroot ~= nil then
            target:add("includedirs", lroot, path.join(lroot, "Headers"))
            local pstart = path.join(lroot, "Library", "plugin_start.cpp")
            if os.isfile(pstart) then
                target:add("files", pstart)
            end
        else
            raise("Could not locate Lilu headers (kern_api.hpp). Ensure Lilu is cloned or present in the workspace.")
        end

        if sdk_inc ~= nil then
            target:add("includedirs", sdk_inc)
        else
            raise("Could not locate MacKernelSDK/Headers. Ensure MacKernelSDK is cloned or present in the workspace.")
        end
    end)
    add_files(
        "NootedRedOpt/NootedRedOpt.cpp",
        "NootedRedOpt/PluginStart.cpp"
    )
    add_cxflags(
        "-mkernel",
        "-fno-builtin",
        "-fno-rtti",
        "-fno-exceptions",
        "-fno-common",
        "-fvisibility=hidden",
        "-fvisibility-inlines-hidden",
        "-D__x86_64__",
        "-D__MACOS__",
        "-DKERNEL",
        "-DKERNEL_PRIVATE",
        "-DDRIVER_PRIVATE",
        "-DAPPLE",
        "-DNeXT",
        {force = true}
    )
    add_ldflags(
        "-mkernel",
        "-nostdlib",
        "-lkmod",
        "-lkmodc++",
        "-lcc_kext",
        "-Wl,-kext",
        "-Wl,-fatal_warnings",
        {force = true}
    )
    after_build(function (target)
        import("core.project.config")
        local mode = config.mode() or "release"
        local kext_dir = path.join(config.buildir(), "macosx", "x86_64", mode, "NootedRedOpt.kext")
        local contents_dir = path.join(kext_dir, "Contents")
        local macos_dir = path.join(contents_dir, "MacOS")
        os.mkdir(macos_dir)
        os.cp("NootedRedOpt/Info.plist", path.join(contents_dir, "Info.plist"))
        os.cp(target:targetfile(), path.join(macos_dir, "NootedRedOpt"))
    end)
