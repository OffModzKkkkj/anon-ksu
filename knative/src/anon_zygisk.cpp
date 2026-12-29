// [MAHI68] anon_zygisk.cpp — módulo Zygisk (NeoZygisk/KSU) da camada nativa ANON.
// Carrega no zygote no boot; por app consulta o companion root (knative.cfg) e
// se ativo hooka os nativos JNI: java/io/UnixFileSystem.getBooleanAttributes0
// (esconde /data/adb, su, magisk, lsposed, frida do File.exists em C).
// build: clang++ -shared -fPIC -O2 -std=c++17 -fno-exceptions -fno-rtti \
//        -I<zygisk> -I<jdk/include> -I<jdk/include/linux> -o zygisk/arm64-v8a.so anon_zygisk.cpp
#include "zygisk.hpp"
#include <cstdio>
#include <cstring>
#include <string>
#include <unistd.h>
#include <fcntl.h>

using namespace zygisk;

static bool hidden_path(const char *p) {
    if (!p) return false;
    if (strstr(p, "/data/adb")) return true;
    if (strstr(p, "/system/bin/su") || strstr(p, "/system/xbin/su") || strstr(p, "/sbin/su")) return true;
    if (strstr(p, "magisk") || strstr(p, "lsposed") || strstr(p, "frida") || strstr(p, "xposed")) return true;
    return false;
}

static jmethodID g_get_path = nullptr;
static jint (*g_orig_attrs)(JNIEnv *, jobject, jobject) = nullptr;

static jint my_get_attrs(JNIEnv *env, jobject thiz, jobject file) {
    if (file && g_get_path) {
        jstring js = (jstring) env->CallObjectMethod(file, g_get_path);
        if (js) {
            const char *p = env->GetStringUTFChars(js, nullptr);
            bool hid = hidden_path(p);
            if (p) env->ReleaseStringUTFChars(js, p);
            env->DeleteLocalRef(js);
            if (hid) return 0;
        }
    }
    if (g_orig_attrs) return g_orig_attrs(env, thiz, file);
    return 0;
}

class AnonNative : public ModuleBase {
public:
    void onLoad(Api *a, JNIEnv *e) override {
        api = a;
        env = e;
    }

    void preAppSpecialize(AppSpecializeArgs *args) override {
        if (!api || !env || !args || !args->nice_name) return;
        const char *proc = env->GetStringUTFChars(args->nice_name, nullptr);
        std::string pkg = proc ? proc : "";
        if (proc) env->ReleaseStringUTFChars(args->nice_name, proc);
        size_t c = pkg.find(':');
        if (c != std::string::npos) pkg = pkg.substr(0, c);
        if (pkg.empty()) return;
        if (!ask_companion(pkg)) return;

        jclass file_cls = env->FindClass("java/io/File");
        if (file_cls) {
            g_get_path = env->GetMethodID(file_cls, "getPath", "()Ljava/lang/String;");
            env->DeleteLocalRef(file_cls);
        }
        JNINativeMethod fm[] = {
            {"getBooleanAttributes0", "(Ljava/io/File;)I", (void *) my_get_attrs},
        };
        api->hookJniNativeMethods(env, "java/io/UnixFileSystem", fm, 1);
        g_orig_attrs = (jint (*)(JNIEnv *, jobject, jobject)) fm[0].fnPtr;
    }

private:
    Api *api = nullptr;
    JNIEnv *env = nullptr;

    bool ask_companion(const std::string &pkg) {
        int fd = api->connectCompanion();
        if (fd < 0) return false;
        std::string req = pkg + "\n";
        ssize_t w = write(fd, req.data(), req.size());
        (void) w;
        char b[8] = {0};
        ssize_t n = read(fd, b, sizeof(b) - 1);
        close(fd);
        return n > 0 && b[0] == '1';
    }
};

REGISTER_ZYGISK_MODULE(AnonNative)

static void trim(std::string &s) {
    while (!s.empty() && (s.back() == '\n' || s.back() == '\r' || s.back() == ' ' || s.back() == '\t')) s.pop_back();
    size_t i = 0;
    while (i < s.size() && (s[i] == ' ' || s[i] == '\t')) i++;
    if (i) s.erase(0, i);
}

static void companion_main(int fd) {
    char buf[256] = {0};
    ssize_t n = read(fd, buf, sizeof(buf) - 1);
    std::string pkg = n > 0 ? std::string(buf, (size_t) n) : "";
    trim(pkg);
    bool on = false;
    if (!pkg.empty()) {
        FILE *f = fopen("/data/adb/anon_phone/knative.cfg", "re");
        if (f) {
            char line[256];
            while (fgets(line, sizeof(line), f)) {
                std::string s = line;
                trim(s);
                if (s == pkg) { on = true; break; }
            }
            fclose(f);
        }
        FILE *lg = fopen("/data/adb/anon_phone/knative.log", "ae");
        if (lg) {
            fprintf(lg, "companion pkg=%s on=%d\n", pkg.c_str(), on ? 1 : 0);
            fclose(lg);
        }
    }
    const char *r = on ? "1\n" : "0\n";
    ssize_t w = write(fd, r, 2);
    (void) w;
}

REGISTER_ZYGISK_COMPANION(companion_main)
