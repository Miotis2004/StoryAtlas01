#!/usr/bin/env python3
"""Generate StoryAtlas.xcodeproj (project.pbxproj + xcshareddata scheme).

Scans StoryAtlas/ for *.swift files and produces a valid Xcode project
with a single native macOS application target and a StoryAtlas scheme.
"""
import os
import uuid

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE_DIR = os.path.join(ROOT, "StoryAtlas")
PROJECT_DIR = os.path.join(ROOT, "StoryAtlas.xcodeproj")
SCHEME_DIR = os.path.join(PROJECT_DIR, "xcshareddata", "xcschemes")
PROJECT_NAME = "StoryAtlas"
BUNDLE_ID = "com.storyatlas.app"
MACOS_TARGET = "27.0"
SWIFT_VERSION = "6.0"


def uid():
    return uuid.uuid4().hex[:24].upper()


def find_sources():
    sources = []
    for dirpath, dirs, files in os.walk(SOURCE_DIR):
        for f in files:
            if f.endswith(".swift"):
                full = os.path.join(dirpath, f)
                rel = os.path.relpath(full, ROOT).replace("\\", "/")
                sources.append(rel)
    return sorted(sources)


def main():
    sources = find_sources()
    print(f"Found {len(sources)} Swift sources")

    project_id = uid()
    target_id = uid()
    main_group_id = uid()
    products_group_id = uid()
    executable_ref_id = uid()
    sources_build_phase_id = uid()
    frameworks_build_phase_id = uid()
    resources_build_phase_id = uid()
    project_config_list_id = uid()
    target_config_list_id = uid()
    project_debug_config_id = uid()
    project_release_config_id = uid()
    target_debug_config_id = uid()
    target_release_config_id = uid()

    file_refs = {rel: uid() for rel in sources}
    build_files = {rel: uid() for rel in sources}

    folder_groups = {}
    top_level_files = []
    for rel in sources:
        parts = rel.split("/")[1:]
        if len(parts) == 1:
            top_level_files.append((rel, parts[0]))
        else:
            folder = "/".join(parts[:-1])
            folder_groups.setdefault(folder, uid())

    main_children = []
    for folder in sorted(folder_groups):
        main_children.append(f"{folder_groups[folder]} /* {folder} */")
    for rel, fname in top_level_files:
        main_children.append(f"{file_refs[rel]} /* {fname} */")

    obj_blocks = []

    def block(obj_id, comment, body):
        obj_blocks.append(f"\t\t{obj_id} /* {comment} */ = {{\n{body}\n\t\t}};")

    block(project_id, "Project object", f'''
			isa = PBXProject;
			attributes = {{
				BuildIndependentTargetsInParallel = 1;
				LastSwiftUpdateCheck = 1600;
				LastUpgradeCheck = 1600;
				TargetAttributes = {{
					{target_id} = {{
						CreatedOnToolsVersion = 27.0;
					}};
				}};
			}};
			buildConfigurationList = {project_config_list_id} /* Build configuration list */;
			developmentRegion = en;
			hasScannedForEncodings = 0;
			knownRegions = (
				en,
				Base,
			);
			mainGroup = {main_group_id} /* main group */;
			minimizedProjectReferenceProxies = 1;
			preferredProjectObjectVersion = 77;
			productRefGroup = {products_group_id} /* Products */;
			projectDirPath = "";
			projectRoot = "";
			resolvesPeerReferences = 1;
			targetAttributes = {{
				{target_id} = {{
					CreatedOnToolsVersion = 27.0;
				}};
			}};
			targets = (
				{target_id} /* {PROJECT_NAME} */,
			);''')

    block(target_id, PROJECT_NAME, f'''
			isa = PBXNativeTarget;
			buildConfigurationList = {target_config_list_id} /* Build configuration list for PBXNativeTarget "{PROJECT_NAME}" */;
			buildPhases = (
				{sources_build_phase_id} /* Sources */,
				{frameworks_build_phase_id} /* Frameworks */,
				{resources_build_phase_id} /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = {PROJECT_NAME};
			productName = {PROJECT_NAME};
			productReference = {executable_ref_id} /* {PROJECT_NAME}.app */;
			productType = "com.apple.product-type.application";''')

    block(products_group_id, "Products", f'''
			isa = PBXGroup;
			children = (
				{executable_ref_id} /* {PROJECT_NAME}.app */,
			);
			name = Products;
			sourceTree = "<group>";''')

    children_str = ",\n".join(f"\t\t\t\t{c}" for c in main_children)
    block(main_group_id, "main group", f'''
			isa = PBXGroup;
			children = (
{children_str}
			);
			name = {PROJECT_NAME};
			path = StoryAtlas;
			sourceTree = "<group>";''')

    for folder, gid in sorted(folder_groups.items()):
        folder_files = []
        for rel in sources:
            parts = rel.split("/")[1:]
            if "/".join(parts[:-1]) == folder:
                folder_files.append((rel, parts[-1]))
        children_str = ",\n".join(
            f"\t\t\t\t{file_refs[rel]} /* {fname} */" for rel, fname in sorted(folder_files, key=lambda x: x[1])
        )
        block(gid, folder, f'''
			isa = PBXGroup;
			children = (
{children_str}
			);
			path = {folder};
			sourceTree = "<group>";''')

    for rel in sources:
        parts = rel.split("/")[1:]
        fname = parts[-1]
        block(file_refs[rel], fname, f'''
			isa = PBXFileReference;
			explicitFileType = "sourcecode.swift";
			path = {fname};
			sourceTree = "<group>";''')

    block(executable_ref_id, f"{PROJECT_NAME}.app", '''
			isa = PBXFileReference;
			explicitFileType = wrapper.application;
			path = StoryAtlas.app;
			sourceTree = "<group>";''')

    for rel in sources:
        fname = rel.split("/")[-1]
        block(build_files[rel], f"{fname} in Sources", f'''
			isa = PBXBuildFile;
			fileRef = {file_refs[rel]} /* {fname} */;''')

    sources_files_str = ",\n".join(
        f"\t\t\t\t{build_files[rel]} /* {rel.split('/')[-1]} in Sources */" for rel in sources
    )
    block(sources_build_phase_id, "Sources", f'''
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
{sources_files_str}
			);
			runOnlyForDeploymentPostprocessing = 0;''')

    block(frameworks_build_phase_id, "Frameworks", '''
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;''')

    block(resources_build_phase_id, "Resources", '''
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;''')

    block(project_config_list_id, "Build configuration list", f'''
			isa = XCConfigurationList;
			buildConfigurations = (
				{project_debug_config_id} /* Debug */,
				{project_release_config_id} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;''')

    block(target_config_list_id, 'Build configuration list for PBXNativeTarget "StoryAtlas"', f'''
			isa = XCConfigurationList;
			buildConfigurations = (
				{target_debug_config_id} /* Debug */,
				{target_release_config_id} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;''')

    project_settings = '''
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ANALYZER_NONNULL = YES;
				CLANG_ENABLE_MODULES = YES;
				CLANG_ENABLE_OBJC_ARC = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				ENABLE_TESTABILITY = YES;
				ENABLE_USER_SCRIPT_SANDBOXING = YES;
				GCC_WARN_64_TO_32_BIT_CONVERSION = YES;
				GCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
				GCC_WARN_UNDECLARED_SELECTOR = YES;
				GCC_WARN_UNINITIALIZED_AUTOMATIC = YES_AGGRESSIVE;
				GCC_WARN_UNUSED_FUNCTION = YES;
				GCC_WARN_UNUSED_VARIABLE = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				MACOSX_DEPLOYMENT_TARGET = 27.0;
				MARKETING_VERSION = 1.0.0;
				ONLY_ACTIVE_ARCH = YES;
				SDKROOT = macosx;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = "6.0";
				VERSIONING_SYSTEM = "apple-generic";
				VERSION_INFO_PREFIX = "";
				VERSION_INFO_SUFFIX = "";'''

    for cfg_id, name in [(project_debug_config_id, "Debug"), (project_release_config_id, "Release")]:
        block(cfg_id, name, f'''
			isa = XCBuildConfiguration;
			buildSettings = {{{project_settings}
			}};
			name = {name};''')

    target_settings = '''
				CLANG_ANALYZER_NONNULL = YES;
				CLANG_ENABLE_MODULES = YES;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				ENABLE_PREVIEWS = YES;
				GENERATE_INFOPLIST_FILE = YES;
				INFOPLIST_KEY_CFBundleDisplayName = StoryAtlas;
				INFOPLIST_KEY_LSMinimumSystemVersion = 27.0;
				INFOPLIST_KEY_NSHighResolutionCapable = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				MACOSX_DEPLOYMENT_TARGET = 27.0;
				MARKETING_VERSION = 1.0.0;
				PRODUCT_BUNDLE_IDENTIFIER = com.storyatlas.app;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = "6.0";
				ENABLE_USER_SCRIPT_SANDBOXING = YES;'''

    for cfg_id, name in [(target_debug_config_id, "Debug"), (target_release_config_id, "Release")]:
        block(cfg_id, name, f'''
			isa = XCBuildConfiguration;
			buildSettings = {{{target_settings}
			}};
			name = {name};''')

    objects_str = "\n".join(obj_blocks)

    pbxproj = f'''// !$*UTF8*$!
{{
	archiveVersion = 1;
	classes = {{}};
	objectVersion = 77;
	objects = {{
{objects_str}
	}};
	rootObject = {project_id} /* Project object */;
}}
'''

    os.makedirs(PROJECT_DIR, exist_ok=True)
    os.makedirs(SCHEME_DIR, exist_ok=True)

    with open(os.path.join(PROJECT_DIR, "project.pbxproj"), "w") as f:
        f.write(pbxproj)

    scheme = f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1600"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES"
      buildArchitectures = "Automatic">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{target_id}"
               BuildableName = "{PROJECT_NAME}.app"
               BlueprintName = "{PROJECT_NAME}"
               ReferencedContainer = "container:StoryAtlas.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.DebuggerType.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.LauncherType.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.DebuggerType.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.LauncherType.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentIdentifier = ""
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES"
      useErrorLogging = "YES"
      showDebugger = "automatic">
      <EnvironmentVariables>
      </EnvironmentVariables>
      <CommandLineArguments>
      </CommandLineArguments>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentIdentifier = "">
      <EnvironmentVariables>
      </EnvironmentVariables>
      <CommandLineArguments>
      </CommandLineArguments>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
'''

    with open(os.path.join(SCHEME_DIR, "StoryAtlas.xcscheme"), "w") as f:
        f.write(scheme)

    print("Generated project and scheme")


if __name__ == "__main__":
    main()
