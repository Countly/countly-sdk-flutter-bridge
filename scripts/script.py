import os
import shutil

#   README
#   This script should be run from the root of the project with the command:
#   python script.py or python3 script.py
#
#   It will check operation constants, provided below, for information regarding what to erase or where to copy
#   That information must be filles before running the script
#
#   Versions
#   0.1
#       - can remove files if relative path to the script is provided
#       - can copy files if file and copy directory information is provided
#   0.2
#       - can modify files
#   0.3
#       - can change the package names in the example app

# OPERATION CONSTANTS
FILES_TO_ERASE = [
    '../android/src/main/java/ly/count/dart/countly_flutter/CountlyMessagingService.java',
    '../ios/countly_flutter.podspec',
    '../ios/countly_flutter/Sources/countly_flutter/CountlyFLPushNotifications.h',
    '../ios/countly_flutter/Sources/countly_flutter/CountlyFLPushNotifications.m'
]  # array of string values. Relative path to the files. Something like: 'android/sth/sth.txt'
FILES_TO_MOVE = [
    [
        'no-push-files/AndroidManifest.xml',
        '../android/src/main/AndroidManifest.xml'
    ],
    [
        'no-push-files/build.gradle',
        '../android/build.gradle'
    ],
    [
        'no-push-files/pubspec.yaml',
        '../pubspec.yaml'
    ],
    [
        'no-push-files/countly_flutter_np.podspec',
        '../ios/countly_flutter_np.podspec'
    ],
    [
        'no-push-files/settings.gradle',
        '../android/settings.gradle'
    ],
    [
        'no-push-files/README.md',
        '../README.md'
    ]
]  # array of, arrays of string tuples. Relative path to the file and the relative path to the copy directory. Something like ['android/sth/sth.txt','android2/folder']
# paths to modify
modPathAndroid = '../android/src/main/java/ly/count/dart/countly_flutter/CountlyFlutterPlugin.java'
modPathIos = '../ios/countly_flutter/Sources/countly_flutter/CountlyFlutterPlugin.m'
modPathCountly = '../lib/src/countly_flutter.dart'
modPathExampleYaml = '../example/pubspec.yaml'
modPathWebConfig = '../lib/src/web/plugin_config.dart'
# paths to change packages
packagePathExample = '../example/lib/'
packagePathExampleIntegrationTest = '../example/integration_test/'
packagePathExampleIntegrationTest_sc1 = '../example/integration_test/scenario_device_id_init/'
packagePathExampleIntegrationTest_sc2 = '../example/integration_test/sc-AP-appPerformanceMonit/'
packagePathLib = '../lib/'
packagePathLibInternal = '../lib/src/'
packagePathIntegrationTest = '../integration_test/'
packagePathTest = '../test/'
# normal and np package names
packagePrefix = 'package:countly_flutter/'
packagePrefixToChange = 'package:countly_flutter_np/'
objectOfComModification = {
    modPathAndroid: {
        'modifications': {
            'import com.google.firebase.messaging.FirebaseMessaging;': 'remove',
            'import com.google.android.gms.tasks.Task;': 'remove',
            'import com.google.android.gms.tasks.OnCompleteListener;': 'remove',
            'import com.google.firebase.FirebaseApp;': 'remove',
            'private final boolean BUILDING_WITH_PUSH_DISABLED = false;': 'private final boolean BUILDING_WITH_PUSH_DISABLED = true;'
        },
        'consecutiveOmits': [
            'FirebaseApp.initializeApp(context);',
            'FirebaseMessaging.getInstance().getToken().addOnCompleteListener(new OnCompleteListener<String>() {',
            '@Override',
            'public void onComplete(@NonNull Task<String> task) {',
            'if (!task.isSuccessful()) {',
            'log("[askForNotificationPermission], Fetching FCM registration token failed", task.getException(), LogLevel.WARNING);',
            'return;',
            '}',
            'String token = task.getResult();',
            'log("FCM Token: " + token, LogLevel.INFO);',
            'refreshPushToken(token, Countly.CountlyMessagingProvider.FCM);',
            '}',
            '});'
        ]
    },
    modPathIos: {
        'modifications': {
            'BOOL BUILDING_WITH_PUSH_DISABLED = false;': 'BOOL BUILDING_WITH_PUSH_DISABLED = true;'
        },
        'consecutiveOmits': []
    },
    modPathCountly: {
        'modifications': {
            'static const bool BUILDING_WITH_PUSH_DISABLED = false;': 'static const bool BUILDING_WITH_PUSH_DISABLED = true;'
        },
        'consecutiveOmits': []
    },
    modPathExampleYaml: {
        'modifications': {
            'countly_flutter:': 'countly_flutter_np:',
        },
        'consecutiveOmits': []
    },
    modPathWebConfig: {
        'modifications': {
            "static const String SDK_NAME = 'dart-flutterb-web';": "static const String SDK_NAME = 'dart-flutterbnp-web';"
        },
        'consecutiveOmits': []
    }
}  # 'modifications' is a map with keys are the lines to remove or modify. 'consecutiveOmits' are a block of lines to remove.

# walks through all files in the project and writes down the paths of the ones you are looking for. Can only work for unique files.
# TODO: Refactor so that it checks only the specified folder and files, like ['android-app', 'gradle']. Makes it easy to find files without the need of relative path information.


def findFilesTo(src, array):
    paths = []
    for root, dirs, files in os.walk(src):
        for file in files:
            for fileName in array:
                if file == fileName:
                    path = os.path.join(root, file)
                    paths.append(path)
    return paths

# loops through the provided array of relative paths and erases each file that exists


def removeFiles(paths, cwd):
    for path in paths:
        path = os.path.join(cwd, path)
        if os.path.exists(path):
            print('Removing:'+path)
            os.remove(path)

# loops through the provided array of relative paths and copies each file that exists


def copyFiles(arrays, cwd):
    for tuple in arrays:
        file = os.path.join(cwd, tuple[0])
        folder = os.path.join(cwd, tuple[1])
        shutil.copy(file, folder)

# Modifies a given document
# (String) filePath - relative path to the file to modify
# (Obj) modificationInfo - object that contains file path as keys and modification and omittance info as values
# (String) modificationType - 'bloc' for block removal, 'mod' for modification


def modifyFile(filePath, modificationInfo, modificationType):
    # reading operations
    with open(filePath, 'r') as f:
        content = f.readlines()
    fileLines = []
    for line in content:
        if modificationType == 'mod':
            # Lines are matched without their indentation, which the replacement keeps.
            strippedLine = line.strip()
            if strippedLine in modificationInfo[filePath]['modifications']:
                replacement = modificationInfo[filePath]['modifications'][strippedLine]
                if replacement == 'remove':
                    print('Removing line: ', line)
                else:
                    indentation = line[:len(line) - len(line.lstrip())]
                    fileLines.append(indentation + replacement + '\n')
                    print('Replacing: ['+line+'] with: ['+replacement+']')
            else:
                fileLines.append(line)
        elif modificationType == 'bloc':
            if modificationInfo[filePath]['consecutiveOmits']:
                if modificationInfo[filePath]['consecutiveOmits'][0] in line.strip('\n'):
                    modificationInfo[filePath]['consecutiveOmits'].pop(0)
                    print('Removing line: ', line)
                else:
                    fileLines.append(line)
            else:
                fileLines.append(line)
    f.close()

    # writing operations
    finalFile = open(filePath, 'w')
    finalFile.writelines(fileLines)
    finalFile.close()
    print('Modified the file:'+filePath)
    
def update_package(directory_path, from_package, to_package):
    for root, dirs, files in os.walk(directory_path):
        for file_name in files:
            file_path = os.path.join(root, file_name)

            # Process only Dart files
            if file_path.endswith('.dart'):
                print(f'Processing file: {file_path}')

                # Read the file content
                with open(file_path, 'r') as file:
                    lines = file.readlines()

                # Process only the first 30 lines as the package import statement is usually in the first 30 lines
                for line_number, line in enumerate(lines[:30], start=1):
                    if from_package in line:
                        lines[line_number -
                              1] = line.replace(from_package, to_package)

                # Write the modified content back to the file
                with open(file_path, 'w') as file:
                    file.writelines(lines)

                print(f'File processed: {file_path}')

# Renames the iOS Swift Package Manager package from countly_flutter to countly_flutter_np.
# Flutter discovers a plugin's SwiftPM package at ios/<package_name>/Package.swift, and the
# np flavor's package name is countly_flutter_np, so the package directory, target directory,
# public-header directory, and the names inside Package.swift must all be renamed to match.
# The Objective-C class (CountlyFlutterPlugin) and pluginClass in pubspec are unchanged.
def renameIosForNp(cwd):
    iosDir = os.path.join(cwd, '../ios')
    oldPkg = os.path.join(iosDir, 'countly_flutter')
    newPkg = os.path.join(iosDir, 'countly_flutter_np')
    if not os.path.exists(oldPkg):
        print('iOS SwiftPM package dir not found, skipping rename:', oldPkg)
        return

    # Rename the inner target dir and its public-header dir before renaming the package dir.
    srcOld = os.path.join(oldPkg, 'Sources', 'countly_flutter')
    incOld = os.path.join(srcOld, 'include', 'countly_flutter')
    if os.path.exists(incOld):
        os.rename(incOld, os.path.join(srcOld, 'include', 'countly_flutter_np'))
    if os.path.exists(srcOld):
        os.rename(srcOld, os.path.join(oldPkg, 'Sources', 'countly_flutter_np'))

    # Rewrite the SwiftPM manifest names (package, target, product/library, header search path).
    pkgSwift = os.path.join(oldPkg, 'Package.swift')
    if os.path.exists(pkgSwift):
        with open(pkgSwift, 'r') as f:
            content = f.read()
        content = content.replace('name: "countly_flutter"', 'name: "countly_flutter_np"')
        content = content.replace('["countly_flutter"]', '["countly_flutter_np"]')
        content = content.replace('name: "countly-flutter"', 'name: "countly-flutter-np"')
        content = content.replace('include/countly_flutter"', 'include/countly_flutter_np"')
        # The push code of the bridge and the bundled iOS SDK is compiled out, as the podspec does.
        content = content.replace('.headerSearchPath(".")', '.headerSearchPath("."),\n                .define("COUNTLY_EXCLUDE_PUSHNOTIFICATIONS")')
        with open(pkgSwift, 'w') as f:
            f.write(content)
        print('Rewrote Package.swift names for countly_flutter_np')

    # The example app's AppDelegate imports the plugin module by name; the np pod's module
    # is countly_flutter_np. (GeneratedPluginRegistrant is regenerated by flutter pub get.)
    appDelegate = os.path.join(cwd, '../example/ios/Runner/AppDelegate.swift')
    if os.path.exists(appDelegate):
        with open(appDelegate, 'r') as f:
            ad = f.read()
        ad = ad.replace('import countly_flutter\n', 'import countly_flutter_np\n')
        with open(appDelegate, 'w') as f:
            f.write(ad)
        print('Updated example AppDelegate import for countly_flutter_np')

    # The example app's Notification Service Extension target references the vendored
    # CountlyNotificationService files by path into the plugin; repoint it at the renamed dir.
    pbxproj = os.path.join(cwd, '../example/ios/Runner.xcodeproj/project.pbxproj')
    if os.path.exists(pbxproj):
        with open(pbxproj, 'r') as f:
            pbx = f.read()
        pbx = pbx.replace('ios/countly_flutter/Sources/countly_flutter/',
                          'ios/countly_flutter_np/Sources/countly_flutter_np/')
        with open(pbxproj, 'w') as f:
            f.write(pbx)
        print('Updated example NSE references for countly_flutter_np')

    # Finally rename the package directory itself.
    os.rename(oldPkg, newPkg)
    print('Renamed iOS SwiftPM package directory to countly_flutter_np')

# Points the submodule, the version tooling, the public API record and CI at the np paths and package name
# (String) cwd - the scripts directory the script runs from


def adaptToolingForNp(cwd):
    pushSources = 'ios/countly_flutter/Sources/countly_flutter/'
    npSources = 'ios/countly_flutter_np/Sources/countly_flutter_np/'
    replacements = {
        '../.gitmodules': [(pushSources, npSources)],
        'sync_sdk_versions.dart': [(pushSources, npSources), ('ios/countly_flutter.podspec', 'ios/countly_flutter_np.podspec')],
        '../.github/scripts/check_version_consistency.py': [(pushSources, npSources), ('ios/countly_flutter.podspec', 'ios/countly_flutter_np.podspec')],
        '../api/countly_flutter.json': [('"packageName": "countly_flutter"', '"packageName": "countly_flutter_np"')],
        # SwiftPM accepts the example's local plugin only from a folder named after the package.
        '../.github/workflows/build.yml': [
            ('path: countly_flutter\n', 'path: countly_flutter_np\n'),
            ('working-directory: countly_flutter\n', 'working-directory: countly_flutter_np\n'),
            ('working-directory: countly_flutter/example\n', 'working-directory: countly_flutter_np/example\n'),
            ('plugin root is named countly_flutter.', 'plugin root is named countly_flutter_np.'),
        ],
    }
    for relativePath, pairs in replacements.items():
        path = os.path.join(cwd, relativePath)
        if not os.path.exists(path):
            print('Not found, skipping:', path)
            continue
        with open(path, 'r', newline='') as f:
            content = f.read()
        for old, new in pairs:
            content = content.replace(old, new)
        if relativePath.endswith('build.yml'):
            # The flavour job generates np from the push sources, which the np tree no longer has.
            start = content.find('  # Regenerates the no-push flavour')
            end = content.find('  # Versions come from')
            if start != -1 and end > start:
                content = content[:start] + content[end:]
        with open(path, 'w', newline='') as f:
            f.write(content)
        print('Adapted for countly_flutter_np:', path)

    # The no-push flavour does not send the push options with init, so its request records leave them out.
    requestsDir = os.path.join(cwd, '../api/requests')
    if os.path.isdir(requestsDir):
        for name in sorted(os.listdir(requestsDir)):
            if not name.endswith('.json'):
                continue
            path = os.path.join(requestsDir, name)
            with open(path, 'r', newline='') as f:
                lines = f.readlines()
            kept = [line for line in lines if '"pushServiceWorkerScope":' not in line]
            if len(kept) != len(lines):
                with open(path, 'w', newline='') as f:
                    f.writelines(kept)
                print('Removed the push options from:', path)

def main():
    # give info about set constants
    print('Paths to erase:')
    for i in FILES_TO_ERASE:
        print(i, end='\n')
    print('Paths to copy:')
    for i in FILES_TO_MOVE:
        print(i, end='\n')
    print('Paths to modify:')
    print(modPathAndroid)
    print(modPathIos)
    print(modPathCountly)
    print(modPathExampleYaml)
    print(modPathWebConfig)
    print('Paths to change packages:')
    print(packagePathExample)
    print(packagePathExampleIntegrationTest)
    print(packagePathExampleIntegrationTest_sc1)
    print(packagePathExampleIntegrationTest_sc2)
    print(packagePathLib)
    print(packagePathLibInternal)
    print(packagePathIntegrationTest)
    print(packagePathTest)

    # ask for permission to run the script
    start = input('Do you want to continue? (y/n)')
    if start == 'y' or start == 'Y' or start == 'yes' or start == 'YES':
        cwd = os.getcwd()  # get current working directory
        removeFiles(FILES_TO_ERASE, cwd)  # remove files
        copyFiles(FILES_TO_MOVE, cwd)  # copies a file
        # modify files
        modifyFile(modPathAndroid, objectOfComModification, 'mod')
        modifyFile(modPathAndroid, objectOfComModification, 'bloc')
        modifyFile(modPathIos, objectOfComModification, 'mod')
        modifyFile(modPathCountly, objectOfComModification, 'mod')
        modifyFile(modPathExampleYaml, objectOfComModification, 'mod')
        modifyFile(modPathWebConfig, objectOfComModification, 'mod')
        # np package update
        update_package(packagePathExample, packagePrefix, packagePrefixToChange)
        update_package(packagePathExampleIntegrationTest, packagePrefix, packagePrefixToChange)
        update_package(packagePathExampleIntegrationTest_sc1, packagePrefix, packagePrefixToChange)
        update_package(packagePathExampleIntegrationTest_sc2, packagePrefix, packagePrefixToChange)
        update_package(packagePathLib, packagePrefix, packagePrefixToChange)
        update_package(packagePathLibInternal, packagePrefix, packagePrefixToChange)
        update_package(packagePathIntegrationTest, packagePrefix, packagePrefixToChange)
        update_package(packagePathTest, packagePrefix, packagePrefixToChange)
        # rename the iOS SwiftPM package to match the np package name
        renameIosForNp(cwd)
        adaptToolingForNp(cwd)
        print('Done')
    else:
        print('Aborted')


if __name__ == '__main__':
    main()
