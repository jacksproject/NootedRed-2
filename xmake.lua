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

local function find_sdk_root(lroot)
    local candidates = {
        "MacKernelSDK",
        "Lilu/MacKernelSDK",
        "../MacKernelSDK",
        "../Lilu/MacKernelSDK",
        "build/MacKernelSDK",
    }
    if lroot ~= nil then
        table.insert(candidates, path.join(lroot, "MacKernelSDK"))
        table.insert(candidates, path.join(path.directory(lroot), "MacKernelSDK"))
    end
    for _, dir in ipairs(candidates) do
        if os.isdir(path.join(dir, "Headers")) then
            return dir
        end
    end
    return nil
end

local function find_sdk_headers(sdk_root)
    if sdk_root ~= nil then
        local inc = path.join(sdk_root, "Headers")
        if os.isdir(inc) then
            return inc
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

local function strip_libz(flags)
    if type(flags) ~= "table" then
        return flags
    end
    local cleaned = {}
    for _, flag in ipairs(flags) do
        if flag ~= "-lz" and flag ~= "-l:libz.tbd" and flag ~= "-l:libz.dylib" and not tostring(flag):match("^%-l:libz%.") then
            table.insert(cleaned, flag)
        end
    end
    return cleaned
end

target("NootedRedOpt")
    set_kind("binary")
    set_plat("macosx")
    set_arch("x86_64")
    set_toolchains("xcode")
    add_defines("MODULE_VERSION=1.0.0", "PRODUCT_NAME=NootedRedOpt")
    on_load(function (target)
        local lroot = find_lilu_root()
        local sdk_root = find_sdk_root(lroot)
        local sdk_inc = find_sdk_headers(sdk_root)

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

        if sdk_root ~= nil then
            for _, libdir in ipairs({
                path.join(sdk_root, "Library"),
                path.join(sdk_root, "Libraries"),
                path.join(sdk_root, "libs"),
                path.join(sdk_root, "lib"),
            }) do
                if os.isdir(libdir) then
                    target:add("linkdirs", libdir)
                end
            end
        end
    end)
    before_link(function (target, opt)
        local links = target:get("links")
        if type(links) == "table" then
            local filtered_links = {}
            for _, l in ipairs(links) do
                if l ~= "z" and l ~= "libz" then
                    table.insert(filtered_links, l)
                end
            end
            target:set("links", filtered_links)
        end
        local ldflags = target:get("ldflags")
        if type(ldflags) == "table" then
            target:set("ldflags", strip_libz(ldflags), {force = true})
        end
        if opt and opt.linkflags then
            opt.linkflags = strip_libz(opt.linkflags)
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
