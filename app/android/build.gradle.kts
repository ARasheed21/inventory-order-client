allprojects {
    repositories {
        google()
        mavenCentral()
        // Paymob's plugin brings its Android library along as a folder.
        maven {
            url = uri(rootProject.project(":flutter_paymob_sdk").projectDir.resolve("libs"))
            content { includeGroup("com.paymob.sdk") }
        }
        // Only for what Paymob's library needs and Maven Central does not have.
        maven {
            url = uri("https://jitpack.io")
            content { includeGroup("com.github.aabhasr1") }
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
