#!/usr/bin/env python3
"""Generates Organaizer.xcodeproj on Mac. Run: python3 generate_project.py"""
from pathlib import Path
import uuid

ROOT = Path(__file__).parent
SRC = ROOT / "Organaizer"
swift_files = sorted(p.relative_to(ROOT).as_posix() for p in SRC.rglob("*.swift"))

def uid():
    return uuid.uuid4().hex[:24].upper()

project_uid = uid()
target_uid = uid()
sources_phase = uid()
resources_phase = uid()
product_uid = uid()
target_config_list = uid()
project_config_list = uid()
debug_config = uid()
release_config = uid()
target_debug = uid()
target_release = uid()
main_group = uid()
products_group = uid()
org_group = uid()
sources_group = uid()

file_refs = {}
build_files = {}
for sf in swift_files:
    file_refs[sf] = uid()
    build_files[sf] = uid()

info_plist = "Organaizer/Info.plist"
assets = "Organaizer/Assets.xcassets"
file_refs[info_plist] = uid()
file_refs[assets] = uid()
build_files[assets] = uid()

product_name = "Organaizer.app"
product_ref = uid()

lines = [
    "// !$*UTF8*$!",
    "{",
    "\tarchiveVersion = 1;",
    "\tclasses = {",
    "\t};",
    "\tobjectVersion = 56;",
    "\tobjects = {",
    f"\t\t{product_ref} /* {product_name} */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = {product_name}; sourceTree = BUILT_PRODUCTS_DIR; }};",
    f"\t\t{file_refs[info_plist]} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = \"<group>\"; }};",
    f"\t\t{file_refs[assets]} /* Assets.xcassets */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; sourceTree = \"<group>\"; }};",
]

for sf in swift_files:
    name = Path(sf).name
    lines.append(f"\t\t{file_refs[sf]} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {name}; sourceTree = \"<group>\"; }};")

lines += [
    f"\t\t{sources_phase} /* Sources */ = {{",
    "\t\t\tisa = PBXSourcesBuildPhase;",
    "\t\t\tbuildActionMask = 2147483647;",
    "\t\t\tfiles = (",
]
for sf in swift_files:
    lines.append(f"\t\t\t\t{build_files[sf]} /* {Path(sf).name} in Sources */,")
lines += [
    "\t\t\t);",
    "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
    "\t\t};",
    f"\t\t{resources_phase} /* Resources */ = {{",
    "\t\t\tisa = PBXResourcesBuildPhase;",
    "\t\t\tbuildActionMask = 2147483647;",
    "\t\t\tfiles = (",
    f"\t\t\t\t{build_files[assets]} /* Assets.xcassets in Resources */,",
    "\t\t\t);",
    "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
    "\t\t};",
    f"\t\t{target_uid} /* Organaizer */ = {{",
    "\t\t\tisa = PBXNativeTarget;",
    '\t\t\tbuildConfigurationList = ' + target_config_list + ' /* Build configuration list for PBXNativeTarget "Organaizer" */;',
    "\t\t\tbuildPhases = (",
    f"\t\t\t\t{sources_phase} /* Sources */,",
    f"\t\t\t\t{resources_phase} /* Resources */,",
    "\t\t\t);",
    "\t\t\tbuildRules = (",
    "\t\t\t);",
    "\t\t\tdependencies = (",
    "\t\t\t);",
    '\t\t\tname = Organaizer;',
    f'\t\t\tproductName = Organaizer;',
    f"\t\t\tproductReference = {product_ref} /* {product_name} */;",
    '\t\t\tproductType = "com.apple.product-type.application";',
    "\t\t};",
    f"\t\t{project_uid} /* Project object */ = {{",
    "\t\t\tisa = PBXProject;",
    "\t\t\tattributes = {",
    "\t\t\t\tBuildIndependentTargetsInParallel = 1;",
    "\t\t\t\tLastSwiftUpdateCheck = 1500;",
    "\t\t\t\tLastUpgradeCheck = 1500;",
    "\t\t\t};",
    f"\t\t\tbuildConfigurationList = {project_config_list} /* Build configuration list for PBXProject \"Organaizer\" */;",
    "\t\t\tcompatibilityVersion = \"Xcode 14.0\";",
    '\t\t\tdevelopmentRegion = en;',
    "\t\t\thasScannedForEncodings = 0;",
    "\t\t\tknownRegions = (",
    "\t\t\t\ten,",
    "\t\t\t\tBase,",
    "\t\t\t);",
    f"\t\t\tmainGroup = {main_group};",
    f"\t\t\tproductRefGroup = {products_group} /* Products */;",
    "\t\t\tprojectDirPath = \"\";",
    "\t\t\tprojectRoot = \"\";",
    "\t\t\ttargets = (",
    f"\t\t\t\t{target_uid} /* Organaizer */,",
    "\t\t\t);",
    "\t\t};",
]

for sf in swift_files:
    lines.append(f"\t\t{build_files[sf]} /* {Path(sf).name} in Sources */ = {{isa = PBXBuildFile; fileRef = {file_refs[sf]} /* {Path(sf).name} */; }};")
lines.append(f"\t\t{build_files[assets]} /* Assets.xcassets in Resources */ = {{isa = PBXBuildFile; fileRef = {file_refs[assets]} /* Assets.xcassets */; }};")

# Groups - organize by folder
def group_for(path_parts, parent_id):
    return uid()

# Simpler: one Organaizer group with all files
org_children = [file_refs[info_plist], file_refs[assets]] + [file_refs[sf] for sf in swift_files]
lines.append(f"\t\t{org_group} /* Organaizer */ = {{")
lines.append("\t\t\tisa = PBXGroup;")
lines.append("\t\t\tchildren = (")
for c in org_children:
    lines.append(f"\t\t\t\t{c},")
lines.append("\t\t\t);")
lines.append('\t\t\tpath = Organaizer;')
lines.append('\t\t\tsourceTree = "<group>";')
lines.append("\t\t};")

lines.append(f"\t\t{products_group} /* Products */ = {{ isa = PBXGroup; children = ({product_ref} /* {product_name} */,); name = Products; sourceTree = \"<group>\"; }};")
lines.append(f"\t\t{main_group} = {{ isa = PBXGroup; children = ({org_group} /* Organaizer */, {products_group} /* Products */,); sourceTree = \"<group>\"; }};")

for cfg_id, name, settings in [
    (debug_config, "Debug", '"DEBUG=1"'),
    (release_config, "Release", ""),
]:
    s = [
        f"\t\t{cfg_id} /* {name} */ = {{",
        "\t\t\tisa = XCBuildConfiguration;",
        "\t\t\tbuildSettings = {",
        "\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;",
        "\t\t\t\tCLANG_ENABLE_MODULES = YES;",
        "\t\t\t\tCOPY_PHASE_STRIP = NO;",
        "\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;",
        "\t\t\t\tSDKROOT = iphoneos;",
        "\t\t\t\tSWIFT_VERSION = 5.0;",
        "\t\t\t};",
        f'\t\t\tname = {name};',
        "\t\t};",
    ]
    lines.extend(s)

for cfg_id, name in [(target_debug, "Debug"), (target_release, "Release")]:
    lines.extend([
        f"\t\t{cfg_id} /* {name} */ = {{",
        "\t\t\tisa = XCBuildConfiguration;",
        "\t\t\tbuildSettings = {",
        "\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;",
        "\t\t\t\tCODE_SIGN_STYLE = Automatic;",
        "\t\t\t\tCURRENT_PROJECT_VERSION = 8;",
        "\t\t\t\tDEVELOPMENT_TEAM = \"\";",
        "\t\t\t\tGENERATE_INFOPLIST_FILE = YES;",
        "\t\t\t\tINFOPLIST_FILE = Organaizer/Info.plist;",
        "\t\t\t\tINFOPLIST_KEY_CFBundleDisplayName = Organaizer;",
        "\t\t\t\tINFOPLIST_KEY_NSUserNotificationsUsageDescription = \"Reminders for tasks and events\";",
        "\t\t\t\tINFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;",
        "\t\t\t\tINFOPLIST_KEY_UILaunchScreen_Generation = YES;",
        "\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (\"$(inherited)\", \"@executable_path/Frameworks\");",
        "\t\t\t\tMARKETING_VERSION = 2.6;",
        "\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.organaizer.app;",
        "\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME)\";",
        "\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;",
        "\t\t\t\tTARGETED_DEVICE_FAMILY = \"1,2\";",
        "\t\t\t};",
        f'\t\t\tname = {name};',
        "\t\t};",
    ])

lines.extend([
    f"\t\t{project_config_list} /* Build configuration list for PBXProject \"Organaizer\" */ = {{",
    "\t\t\tisa = XCConfigurationList;",
    "\t\t\tbuildConfigurations = (",
    f"\t\t\t\t{debug_config} /* Debug */,",
    f"\t\t\t\t{release_config} /* Release */,",
    "\t\t\t);",
    "\t\t\tdefaultConfigurationIsVisible = 0;",
    "\t\t\tdefaultConfigurationName = Release;",
    "\t\t};",
    f"\t\t{target_config_list} /* Build configuration list for PBXNativeTarget \"Organaizer\" */ = {{",
    "\t\t\tisa = XCConfigurationList;",
    "\t\t\tbuildConfigurations = (",
    f"\t\t\t\t{target_debug} /* Debug */,",
    f"\t\t\t\t{target_release} /* Release */,",
    "\t\t\t);",
    "\t\t\tdefaultConfigurationIsVisible = 0;",
    "\t\t\tdefaultConfigurationName = Release;",
    "\t\t};",
    "\t};",
    f"\trootObject = {project_uid} /* Project object */;",
    "}",
])

out = ROOT / "Organaizer.xcodeproj" / "project.pbxproj"
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text("\n".join(lines), encoding="utf-8")
workspace = ROOT / "Organaizer.xcodeproj" / "project.xcworkspace" / "contents.xcworkspacedata"
workspace.parent.mkdir(parents=True, exist_ok=True)
workspace.write_text(
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<Workspace version="1.0">\n'
    '   <FileRef location="self:"></FileRef>\n'
    '</Workspace>\n',
    encoding="utf-8",
)
print(f"Generated {out} with {len(swift_files)} Swift files")
