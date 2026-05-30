allprojects {
    repositories {
        google()
        mavenCentral()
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
subprojects {
    fun configureNamespace(p: Project) {
        try {
            // Strip package attribute from AndroidManifest.xml if it exists to avoid AGP 8+ errors
            val manifestFile = p.file("src/main/AndroidManifest.xml")
            if (manifestFile.exists()) {
                val content = manifestFile.readText()
                if (content.contains("package=")) {
                    val cleaned = content.replace(Regex("""package\s*=\s*"[^"]+""""), "")
                    manifestFile.writeText(cleaned)
                }
            }
        } catch (e: Exception) {
            // Ignore file read/write exceptions
        }

        try {
            val android = p.extensions.findByName("android")
            if (android != null) {
                val getNamespace = android.javaClass.getMethod("getNamespace")
                val setNamespace = android.javaClass.getMethod("setNamespace", String::class.java)
                if (getNamespace.invoke(android) == null) {
                    val packageName = p.name.toLowerCase()
                        .replace("-", ".")
                        .replace("_", ".")
                        .replace(" ", ".")
                    setNamespace.invoke(android, "com.shirthik.vaultflow.$packageName")
                }

                // Force compileSdk to 36 for all plugin subprojects to support image_picker and isar_flutter_libs
                try {
                    val setCompileSdk = android.javaClass.getMethod("setCompileSdk", java.lang.Integer::class.java)
                    setCompileSdk.invoke(android, 36)
                } catch (e: Exception) {
                    try {
                        val setCompileSdkVersion = android.javaClass.getMethod("setCompileSdkVersion", Int::class.javaPrimitiveType)
                        setCompileSdkVersion.invoke(android, 36)
                    } catch (ex: Exception) {}
                }
            }
        } catch (e: Exception) {
            // Ignore if android extension does not support namespace or compileSdk configuration
        }
    }

    if (project.state.executed) {
        configureNamespace(project)
    } else {
        project.afterEvaluate {
            configureNamespace(this)
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
