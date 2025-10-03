buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Firebase dependencies removed
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
    
    // Force AndroidX dependencies
    configurations.all {
        resolutionStrategy {
            force("androidx.annotation:annotation:1.7.1")
            force("androidx.core:core:1.13.1")
            force("androidx.appcompat:appcompat:1.6.1")
            force("androidx.activity:activity:1.9.2")
            force("androidx.fragment:fragment:1.8.5")
            force("androidx.core:core-ktx:1.13.1")
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
