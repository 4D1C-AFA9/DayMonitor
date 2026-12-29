#!/usr/bin/env python3
"""生成 DayMonitor.xcodeproj/project.pbxproj 与共享 scheme。"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROJECT_DIR = ROOT / "DayMonitor.xcodeproj"
SCHEME_DIR = PROJECT_DIR / "xcshareddata" / "xcschemes"

BUNDLE_ID = "com.daytodo.monitor"
DEPLOYMENT_TARGET = "16.0"


def uid(group: int, n: int) -> str:
    """2 位组号 + 22 位序号，纯十六进制 24 位。"""
    return f"{group:02X}{n:022X}"


ID = {
    "PROJECT": uid(1, 1),
    "TARGET": uid(2, 1),
    "APP_REF": uid(3, 1),
    "GRP_MAIN": uid(4, 1),
    "GRP_SRC": uid(4, 2),
    "GRP_PRODUCTS": uid(4, 3),
    "FR_APP": uid(5, 1),       # MonitorApp.swift
    "FR_METRICS": uid(5, 2),   # Metrics.swift
    "FR_BG": uid(5, 3),        # BackgroundSampler.swift
    "FR_MODEL": uid(5, 4),     # MonitorModel.swift
    "FR_VIEW": uid(5, 5),      # DashboardView.swift
    "FR_INFO": uid(5, 6),      # Info.plist
    "FR_ASSETS": uid(5, 7),    # Assets.xcassets
    "BF_APP": uid(6, 1),
    "BF_METRICS": uid(6, 2),
    "BF_BG": uid(6, 3),
    "BF_MODEL": uid(6, 4),
    "BF_VIEW": uid(6, 5),
    "BF_ASSETS": uid(6, 6),
    "PH_SOURCES": uid(7, 1),
    "PH_FRAMEWORKS": uid(7, 2),
    "PH_RESOURCES": uid(7, 3),
    "CFG_LIST_PROJECT": uid(8, 1),
    "CFG_LIST_TARGET": uid(8, 2),
    "CFG_PROJECT_DEBUG": uid(9, 1),
    "CFG_PROJECT_RELEASE": uid(9, 2),
    "CFG_TARGET_DEBUG": uid(9, 3),
    "CFG_TARGET_RELEASE": uid(9, 4),
}

PBXPROJ = """// !$*UTF8*$!
{
	archiveVersion = 1;
	classes = {
	};
	objectVersion = 56;
	objects = {

/* Begin PBXBuildFile section */
		{{BF_APP}} /* MonitorApp.swift in Sources */ = {isa = PBXBuildFile; fileRef = {{FR_APP}} /* MonitorApp.swift */; };
		{{BF_METRICS}} /* Metrics.swift in Sources */ = {isa = PBXBuildFile; fileRef = {{FR_METRICS}} /* Metrics.swift */; };
		{{BF_BG}} /* BackgroundSampler.swift in Sources */ = {isa = PBXBuildFile; fileRef = {{FR_BG}} /* BackgroundSampler.swift */; };
		{{BF_MODEL}} /* MonitorModel.swift in Sources */ = {isa = PBXBuildFile; fileRef = {{FR_MODEL}} /* MonitorModel.swift */; };
		{{BF_VIEW}} /* DashboardView.swift in Sources */ = {isa = PBXBuildFile; fileRef = {{FR_VIEW}} /* DashboardView.swift */; };
		{{BF_ASSETS}} /* Assets.xcassets in Resources */ = {isa = PBXBuildFile; fileRef = {{FR_ASSETS}} /* Assets.xcassets */; };
/* End PBXBuildFile section */

/* Begin PBXFileReference section */
		{{APP_REF}} /* DayMonitor.app */ = {isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = DayMonitor.app; sourceTree = BUILT_PRODUCTS_DIR; };
		{{FR_APP}} /* MonitorApp.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = MonitorApp.swift; sourceTree = "<group>"; };
		{{FR_METRICS}} /* Metrics.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = Metrics.swift; sourceTree = "<group>"; };
		{{FR_BG}} /* BackgroundSampler.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = BackgroundSampler.swift; sourceTree = "<group>"; };
		{{FR_MODEL}} /* MonitorModel.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = MonitorModel.swift; sourceTree = "<group>"; };
		{{FR_VIEW}} /* DashboardView.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = DashboardView.swift; sourceTree = "<group>"; };
		{{FR_INFO}} /* Info.plist */ = {isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; };
		{{FR_ASSETS}} /* Assets.xcassets */ = {isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; sourceTree = "<group>"; };
/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
		{{PH_FRAMEWORKS}} /* Frameworks */ = {
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
		{{GRP_MAIN}} = {
			isa = PBXGroup;
			children = (
				{{GRP_SRC}} /* DayMonitor */,
				{{GRP_PRODUCTS}} /* Products */,
			);
			sourceTree = "<group>";
		};
		{{GRP_SRC}} /* DayMonitor */ = {
			isa = PBXGroup;
			children = (
				{{FR_APP}} /* MonitorApp.swift */,
				{{FR_METRICS}} /* Metrics.swift */,
				{{FR_BG}} /* BackgroundSampler.swift */,
				{{FR_MODEL}} /* MonitorModel.swift */,
				{{FR_VIEW}} /* DashboardView.swift */,
				{{FR_INFO}} /* Info.plist */,
				{{FR_ASSETS}} /* Assets.xcassets */,
			);
			path = DayMonitor;
			sourceTree = "<group>";
		};
		{{GRP_PRODUCTS}} /* Products */ = {
			isa = PBXGroup;
			children = (
				{{APP_REF}} /* DayMonitor.app */,
			);
			name = Products;
			sourceTree = "<group>";
		};
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
		{{TARGET}} /* DayMonitor */ = {
			isa = PBXNativeTarget;
			buildConfigurationList = {{CFG_LIST_TARGET}} /* Build configuration list for PBXNativeTarget "DayMonitor" */;
			buildPhases = (
				{{PH_SOURCES}} /* Sources */,
				{{PH_FRAMEWORKS}} /* Frameworks */,
				{{PH_RESOURCES}} /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = DayMonitor;
			productName = DayMonitor;
			productReference = {{APP_REF}} /* DayMonitor.app */;
			productType = "com.apple.product-type.application";
		};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
		{{PROJECT}} /* Project object */ = {
			isa = PBXProject;
			attributes = {
				BuildIndependentTargetsInParallel = 1;
				LastSwiftUpdateCheck = 1500;
				LastUpgradeCheck = 1500;
				TargetAttributes = {
					{{TARGET}} = {
						CreatedOnToolsVersion = 15.0;
					};
				};
			};
			buildConfigurationList = {{CFG_LIST_PROJECT}} /* Build configuration list for PBXProject "DayMonitor" */;
			compatibilityVersion = "Xcode 14.0";
			developmentRegion = en;
			hasScannedForEncodings = 0;
			knownRegions = (
				en,
				Base,
			);
			mainGroup = {{GRP_MAIN}};
			productRefGroup = {{GRP_PRODUCTS}} /* Products */;
			projectDirPath = "";
			projectRoot = "";
			targets = (
				{{TARGET}} /* DayMonitor */,
			);
		};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
		{{PH_RESOURCES}} /* Resources */ = {
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{{BF_ASSETS}} /* Assets.xcassets in Resources */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
		{{PH_SOURCES}} /* Sources */ = {
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
				{{BF_APP}} /* MonitorApp.swift in Sources */,
				{{BF_METRICS}} /* Metrics.swift in Sources */,
				{{BF_BG}} /* BackgroundSampler.swift in Sources */,
				{{BF_MODEL}} /* MonitorModel.swift in Sources */,
				{{BF_VIEW}} /* DashboardView.swift in Sources */,
			);
			runOnlyForDeploymentPostprocessing = 0;
		};
/* End PBXSourcesBuildPhase section */

/* Begin XCBuildConfiguration section */
		{{CFG_PROJECT_DEBUG}} /* Debug */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				CLANG_ENABLE_OBJC_ARC = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = dwarf;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				ENABLE_TESTABILITY = YES;
				GCC_C_LANGUAGE_STANDARD = gnu17;
				GCC_NO_COMMON_BLOCKS = YES;
				GCC_OPTIMIZATION_LEVEL = 0;
				GCC_PREPROCESSOR_DEFINITIONS = (
					"DEBUG=1",
					"$(inherited)",
				);
				IPHONEOS_DEPLOYMENT_TARGET = {{DEPLOYMENT_TARGET}};
				MTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;
				MTL_FAST_MATH = YES;
				ONLY_ACTIVE_ARCH = YES;
				SDKROOT = iphoneos;
				SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;
				SWIFT_OPTIMIZATION_LEVEL = "-Onone";
				SWIFT_VERSION = 5.0;
			};
			name = Debug;
		};
		{{CFG_PROJECT_RELEASE}} /* Release */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				CLANG_ENABLE_OBJC_ARC = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
				ENABLE_NS_ASSERTIONS = NO;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				GCC_C_LANGUAGE_STANDARD = gnu17;
				GCC_NO_COMMON_BLOCKS = YES;
				IPHONEOS_DEPLOYMENT_TARGET = {{DEPLOYMENT_TARGET}};
				MTL_ENABLE_DEBUG_INFO = NO;
				MTL_FAST_MATH = YES;
				SDKROOT = iphoneos;
				SWIFT_COMPILATION_MODE = wholemodule;
				SWIFT_VERSION = 5.0;
				VALIDATE_PRODUCT = YES;
			};
			name = Release;
		};
		{{CFG_TARGET_DEBUG}} /* Debug */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
				ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				ENABLE_PREVIEWS = YES;
				INFOPLIST_FILE = DayMonitor/Info.plist;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
				);
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = {{BUNDLE_ID}};
				PRODUCT_NAME = "$(TARGET_NAME)";
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = 1;
			};
			name = Debug;
		};
		{{CFG_TARGET_RELEASE}} /* Release */ = {
			isa = XCBuildConfiguration;
			buildSettings = {
				ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
				ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				ENABLE_PREVIEWS = YES;
				INFOPLIST_FILE = DayMonitor/Info.plist;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
				);
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = {{BUNDLE_ID}};
				PRODUCT_NAME = "$(TARGET_NAME)";
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = 1;
			};
			name = Release;
		};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
		{{CFG_LIST_PROJECT}} /* Build configuration list for PBXProject "DayMonitor" */ = {
			isa = XCConfigurationList;
			buildConfigurations = (
				{{CFG_PROJECT_DEBUG}} /* Debug */,
				{{CFG_PROJECT_RELEASE}} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		};
		{{CFG_LIST_TARGET}} /* Build configuration list for PBXNativeTarget "DayMonitor" */ = {
			isa = XCConfigurationList;
			buildConfigurations = (
				{{CFG_TARGET_DEBUG}} /* Debug */,
				{{CFG_TARGET_RELEASE}} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		};
/* End XCConfigurationList section */
	};
	rootObject = {{PROJECT}} /* Project object */;
}
"""

SCHEME = """<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1500"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{{TARGET}}"
               BuildableName = "DayMonitor.app"
               BlueprintName = "DayMonitor"
               ReferencedContainer = "container:DayMonitor.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{{TARGET}}"
            BuildableName = "DayMonitor.app"
            BlueprintName = "DayMonitor"
            ReferencedContainer = "container:DayMonitor.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{{TARGET}}"
            BuildableName = "DayMonitor.app"
            BlueprintName = "DayMonitor"
            ReferencedContainer = "container:DayMonitor.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""


def render(template: str) -> str:
    mapping = dict(ID)
    mapping["DEPLOYMENT_TARGET"] = DEPLOYMENT_TARGET
    mapping["BUNDLE_ID"] = BUNDLE_ID
    for key, value in mapping.items():
        template = template.replace("{{" + key + "}}", value)
    return template


def main():
    pbxproj = render(PBXPROJ)
    scheme = render(SCHEME)

    PROJECT_DIR.mkdir(parents=True, exist_ok=True)
    SCHEME_DIR.mkdir(parents=True, exist_ok=True)

    (PROJECT_DIR / "project.pbxproj").write_text(pbxproj, encoding="utf-8")
    (SCHEME_DIR / "DayMonitor.xcscheme").write_text(scheme, encoding="utf-8")

    assert pbxproj.count("{") == pbxproj.count("}"), "pbxproj 花括号不平衡"
    assert "{{" not in pbxproj and "}}" not in pbxproj, "pbxproj 仍有未替换占位符"
    assert "{{" not in scheme, "scheme 仍有未替换占位符"
    assert all(len(v) == 24 for v in ID.values()), "存在非 24 位 UUID"
    assert len(set(ID.values())) == len(ID), "存在重复 UUID"
    assert all(set(v) <= set("0123456789ABCDEF") for v in ID.values()), "UUID 含非十六进制字符"

    print(f"wrote {PROJECT_DIR / 'project.pbxproj'}")
    print(f"wrote {SCHEME_DIR / 'DayMonitor.xcscheme'}")


if __name__ == "__main__":
    main()
