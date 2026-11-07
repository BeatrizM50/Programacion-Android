import com.android.build.gradle.BaseExtension

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Ajustes locales: el SDK solo tiene la plataforma android-36 y CMake 4.1.2.
// Los plugins jni/jni_flutter (sqlite3) fijan compileSdk 35 y el CMake por
// defecto de AGP (3.22.1), que no están instalados y no se pueden descargar.
subprojects {
    afterEvaluate {
        val androidExt = extensions.findByName("android")
        if (androidExt is BaseExtension) {
            if (androidExt.compileSdkVersion == "android-35" || androidExt.compileSdkVersion == "35") {
                androidExt.compileSdkVersion(36)
            }
            if (project.name == "jni") {
                androidExt.externalNativeBuild.cmake.version = "4.1.2"
            }
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
