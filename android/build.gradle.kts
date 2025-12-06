allprojects {
    repositories {
        google()
        mavenCentral()
        // Flutter engine artifacts repository (required for Gradle to download Flutter AARs)
        maven("https://storage.googleapis.com/download.flutter.io")
    }
}

// Add Google Services plugin classpath so the Android app module
// can apply it when a `google-services.json` is present.
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.google.gms:google-services:4.4.0")
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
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
