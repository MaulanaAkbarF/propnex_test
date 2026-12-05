#include <jni.h>
#include <string>
#include <vector>
#include <unistd.h>
#include <sys/ptrace.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdlib.h>
#include <signal.h>
#include <dirent.h>
#include <cstring>
#include <atomic>
#include <ctime>
#include <cstdint>
#include <cctype>
#include <android/log.h>
#include <sys/mman.h>
#include <cstdio>

template <size_t N>
struct ObfStr {
    char data[N];
    constexpr ObfStr(const char (&str)[N]) : data{} {
        for (size_t i = 0; i < N; ++i) {
            data[i] = str[i] ^ 0x5C;
        }
    }
    std::string get() const {
        std::string s;
        s.resize(N - 1);
        for (size_t i = 0; i < N - 1; ++i) {
            s[i] = data[i] ^ 0x5C;
        }
        return s;
    }
};

template <size_t N>
constexpr ObfStr<N> makeObf(const char (&str)[N]) {
    return ObfStr<N>(str);
}

static constexpr auto kStrStatus = makeObf("/proc/self/status");
static constexpr auto kStrMaps = makeObf("/proc/self/maps");
static constexpr auto kStrTcp = makeObf("/proc/net/tcp");
static constexpr auto kStrTcp6 = makeObf("/proc/net/tcp6");
static constexpr auto kStrTask = makeObf("/proc/self/task");
static constexpr auto kStrFd = makeObf("/proc/self/fd");
static constexpr auto kStrMountInfo = makeObf("/proc/self/mountinfo");
static constexpr auto kStrTracer = makeObf("TracerPid:");
static constexpr auto kStrLogTag = makeObf("SecurityCheck");

static constexpr auto kSigFridaAgent = makeObf("frida-agent");
static constexpr auto kSigFridaGadget = makeObf("frida-gadget");
static constexpr auto kSigGumJs = makeObf("gum-js-loop");
static constexpr auto kSigLibXposed = makeObf("libxposed");
static constexpr auto kSigLibDobby = makeObf("libdobby.so");
static constexpr auto kSigGdbServer = makeObf("gdbserver");
static constexpr auto kSigHluda = makeObf("hluda");
static constexpr auto kSigLinjector = makeObf("linjector");

static constexpr auto kSigGmain = makeObf("gmain");
static constexpr auto kSigPoolFrida = makeObf("pool-frida");
static constexpr auto kSigGdbus = makeObf("gdbus");

static constexpr auto kSigLibMagisk = makeObf("libmagisk");
static constexpr auto kSigLibZygisk = makeObf("libzygisk");
static constexpr auto kSigShamiko = makeObf("shamiko");
static constexpr auto kSigLibRiru = makeObf("libriru");
static constexpr auto kSigLsposed = makeObf("lsposed");
static constexpr auto kSigEdXposed = makeObf("edxposed");
static constexpr auto kSigLibSubstrate = makeObf("libsubstrate");
static constexpr auto kSigLibCustomRuntime = makeObf("libandroidruntime-custom");

static constexpr auto kSigMagisk = makeObf("magisk");
static constexpr auto kSigTmpfs = makeObf("tmpfs");
static constexpr auto kSigSystem = makeObf("/system");
static constexpr auto kSigVendor = makeObf("/vendor");

static constexpr auto kPathSbinMagisk = makeObf("/sbin/.magisk");
static constexpr auto kPathDataAdbMagisk = makeObf("/data/adb/magisk");
static constexpr auto kPathDataAdbModules = makeObf("/data/adb/modules");

static constexpr auto kSigSoName = makeObf("libsecurity_check.so");
static constexpr uint32_t kExpectedSoCrc32 = 0x5A1F2C3D; // Nilai placeholder; kalibrasikan per build rilis
static bool sEnableSoIntegrityCheck = false; // Nonaktif secara bawaan sampai dikalibrasi

static constexpr auto kChallengeSecretKey = makeObf("b0il3rpl4t3_s3cur1ty_k3y_2026");

static void killCurrentProcess() {
    kill(getpid(), SIGKILL);
    _exit(1);
}

static bool isTracerPresent() {
    std::string path = kStrStatus.get();
    int fd = open(path.c_str(), O_RDONLY);
    if (fd < 0) return false;

    char buffer[2048];
    ssize_t bytesRead = read(fd, buffer, sizeof(buffer) - 1);
    close(fd);
    if (bytesRead <= 0) return false;

    buffer[bytesRead] = '\0';
    std::string tracerKey = kStrTracer.get();
    char* tracerLine = strstr(buffer, tracerKey.c_str());
    if (tracerLine) {
        int tracerPid = atoi(tracerLine + tracerKey.length());
        return tracerPid > 0;
    }
    return false;
}

static bool isFridaInMemory() {
    std::string path = kStrMaps.get();
    FILE* fp = fopen(path.c_str(), "r");
    if (!fp) return false;

    std::string sigAgent = kSigFridaAgent.get();
    std::string sigGadget = kSigFridaGadget.get();
    std::string sigGum = kSigGumJs.get();
    std::string sigXposed = kSigLibXposed.get();
    std::string sigDobby = kSigLibDobby.get();
    std::string sigGdb = kSigGdbServer.get();
    std::string sigHluda = kSigHluda.get();
    std::string sigLinjector = kSigLinjector.get();

    char line[1024];
    while (fgets(line, sizeof(line), fp)) {
        if (strstr(line, sigAgent.c_str()) ||
            strstr(line, sigGadget.c_str()) ||
            strstr(line, sigGum.c_str()) ||
            strstr(line, sigXposed.c_str()) ||
            strstr(line, sigDobby.c_str()) ||
            strstr(line, sigGdb.c_str()) ||
            strstr(line, sigHluda.c_str()) ||
            strstr(line, sigLinjector.c_str())) {
            fclose(fp);
            return true;
        }
    }
    fclose(fp);
    return false;
}

static bool checkTcpFile(const std::string& filePath) {
    FILE* fp = fopen(filePath.c_str(), "r");
    if (!fp) return false;

    char line[512];
    while (fgets(line, sizeof(line), fp)) {
        if ((strstr(line, ":69A2") || strstr(line, ":69A3")) && strstr(line, " 0A ")) {
            fclose(fp);
            return true;
        }
    }
    fclose(fp);
    return false;
}

static bool isFridaPortOpen() {
    return checkTcpFile(kStrTcp.get()) || checkTcpFile(kStrTcp6.get());
}

static bool isRwxMemoryPresent() {
    std::string path = kStrMaps.get();
    FILE* fp = fopen(path.c_str(), "r");
    if (!fp) return false;

    char line[1024];
    while (fgets(line, sizeof(line), fp)) {
        char* perm = strchr(line, ' ');
        if (perm) {
            perm++;
            if (strncmp(perm, "rwxp", 4) == 0) {
                fclose(fp);
                return true;
            }
        }
    }
    fclose(fp);
    return false;
}

static bool isFridaDbusPortOpen() {
    std::string tcpPath = kStrTcp.get();
    FILE* fp = fopen(tcpPath.c_str(), "r");
    if (!fp) return false;

    char line[512];
    std::vector<int> portsToCheck;

    while (fgets(line, sizeof(line), fp)) {
        if (strstr(line, " 0A ")) {
            char localAddr[64] = {0};
            if (sscanf(line, "%*d: %63s", localAddr) == 1) {
                char* colon = strchr(localAddr, ':');
                if (colon) {
                    *colon = '\0';
                    unsigned int ip = 0;
                    unsigned int port = 0;
                    if (sscanf(localAddr, "%X", &ip) == 1 && sscanf(colon + 1, "%X", &port) == 1) {
                        if (ip == 0x0100007F || ip == 0x00000000) {
                            if (port > 1024 && port < 65535) {
                                portsToCheck.push_back(static_cast<int>(port));
                            }
                        }
                    }
                }
            }
        }
    }
    fclose(fp);

    size_t count = portsToCheck.size() > 6 ? 6 : portsToCheck.size();
    for (size_t i = 0; i < count; ++i) {
        int port = portsToCheck[i];
        int sock = socket(AF_INET, SOCK_STREAM, 0);
        if (sock < 0) continue;

        struct timeval tv;
        tv.tv_sec = 0;
        tv.tv_usec = 40000;
        setsockopt(sock, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof(tv));
        setsockopt(sock, SOL_SOCKET, SO_SNDTIMEO, &tv, sizeof(tv));

        struct sockaddr_in addr;
        memset(&addr, 0, sizeof(addr));
        addr.sin_family = AF_INET;
        addr.sin_port = htons(static_cast<uint16_t>(port));
        addr.sin_addr.s_addr = inet_addr("127.0.0.1");

        if (connect(sock, reinterpret_cast<struct sockaddr*>(&addr), sizeof(addr)) == 0) {
            const char probe[] = "\0AUTH\r\n";
            send(sock, probe, sizeof(probe) - 1, 0);

            char response[64];
            memset(response, 0, sizeof(response));
            ssize_t n = recv(sock, response, sizeof(response) - 1, 0);
            close(sock);

            if (n > 0) {
                if (strstr(response, "REJECTED") || strstr(response, "DBus")) {
                    return true;
                }
            }
        } else {
            close(sock);
        }
    }

    return false;
}

static bool isFunctionInlineHooked(const void* funcPtr) {
    if (!funcPtr) return false;
    const uint8_t* code = reinterpret_cast<const uint8_t*>(funcPtr);

#if defined(__aarch64__)
    uint32_t insn0 = *reinterpret_cast<const uint32_t*>(code);
    uint32_t insn1 = *reinterpret_cast<const uint32_t*>(code + 4);

    // LDR X16, #8; BR X16 (0x58000050, 0xd61f0200) - Pola trampoline 64-bit umum Frida/Dobby
    if (insn0 == 0x58000050 && insn1 == 0xd61f0200) {
        return true;
    }
    // LDR X17, #8; BR X17 (0x58000051, 0xd61f0220)
    if (insn0 == 0x58000051 && insn1 == 0xd61f0220) {
        return true;
    }
    // BR X16 atau BR X17 langsung
    if (insn0 == 0xd61f0200 || insn0 == 0xd61f0220) {
        return true;
    }
#elif defined(__arm__)
    uint32_t insn0 = *reinterpret_cast<const uint32_t*>(code);
    // LDR PC, [PC, #-4] (0xe51ff004) atau LDR PC, [PC, #0] (0xe59ff000)
    if (insn0 == 0xe51ff004 || insn0 == 0xe59ff000) {
        return true;
    }
#elif defined(__x86_64__) || defined(__i386__)
    // JMP rel32 (0xE9), JMP rel8 (0xEB), JMP indirect (0xFF 0x25)
    if (code[0] == 0xE9 || code[0] == 0xEB) {
        return true;
    }
    if (code[0] == 0xFF && code[1] == 0x25) {
        return true;
    }
#endif
    return false;
}

static bool isInlineHookPresent() {
    return isFunctionInlineHooked(reinterpret_cast<const void*>(static_cast<int (*)(const char*, int, ...)>(open))) ||
           isFunctionInlineHooked(reinterpret_cast<const void*>(read)) ||
           isFunctionInlineHooked(reinterpret_cast<const void*>(ptrace)) ||
           isFunctionInlineHooked(reinterpret_cast<const void*>(kill)) ||
           isFunctionInlineHooked(reinterpret_cast<const void*>(connect)) ||
           isFunctionInlineHooked(reinterpret_cast<const void*>(mprotect)) ||
           isFunctionInlineHooked(reinterpret_cast<const void*>(mmap));
}

static bool isFridaThreadRunning() {
    std::string taskPath = kStrTask.get();
    DIR* dir = opendir(taskPath.c_str());
    if (!dir) return false;

    std::string sigGmain = kSigGmain.get();
    std::string sigGum = kSigGumJs.get();
    std::string sigPool = kSigPoolFrida.get();
    std::string sigGdbus = kSigGdbus.get();

    struct dirent* entry;
    while ((entry = readdir(dir)) != nullptr) {
        if (entry->d_type == DT_DIR && entry->d_name[0] != '.') {
            std::string commPath = taskPath + "/" + entry->d_name + "/comm";
            int fd = open(commPath.c_str(), O_RDONLY);
            if (fd >= 0) {
                char comm[128];
                ssize_t n = read(fd, comm, sizeof(comm) - 1);
                close(fd);
                if (n > 0) {
                    comm[n] = '\0';
                    if (strstr(comm, sigGmain.c_str()) ||
                        strstr(comm, sigGum.c_str()) ||
                        strstr(comm, sigPool.c_str()) ||
                        strstr(comm, sigGdbus.c_str())) {
                        closedir(dir);
                        return true;
                    }
                }
            }
        }
    }
    closedir(dir);
    return false;
}

static bool isFridaPipePresent() {
    std::string fdPath = kStrFd.get();
    DIR* dir = opendir(fdPath.c_str());
    if (!dir) return false;

    std::string sigFrida = kSigFridaAgent.get().substr(0, 5);
    std::string sigLinjector = kSigLinjector.get();

    struct dirent* entry;
    char linkTarget[512];
    while ((entry = readdir(dir)) != nullptr) {
        if (entry->d_name[0] != '.') {
            std::string fullPath = fdPath + "/" + entry->d_name;
            ssize_t len = readlink(fullPath.c_str(), linkTarget, sizeof(linkTarget) - 1);
            if (len > 0) {
                linkTarget[len] = '\0';
                if (strstr(linkTarget, sigFrida.c_str()) || strstr(linkTarget, sigLinjector.c_str())) {
                    closedir(dir);
                    return true;
                }
            }
        }
    }
    closedir(dir);
    return false;
}

static bool isRootHidingInMemory() {
    std::string path = kStrMaps.get();
    FILE* fp = fopen(path.c_str(), "r");
    if (!fp) return false;

    std::string sigMagisk = kSigLibMagisk.get();
    std::string sigZygisk = kSigLibZygisk.get();
    std::string sigShamiko = kSigShamiko.get();
    std::string sigRiru = kSigLibRiru.get();
    std::string sigLsposed = kSigLsposed.get();
    std::string sigEdXposed = kSigEdXposed.get();
    std::string sigSubstrate = kSigLibSubstrate.get();
    std::string sigCustomRuntime = kSigLibCustomRuntime.get();

    char line[1024];
    while (fgets(line, sizeof(line), fp)) {
        if (strstr(line, sigMagisk.c_str()) ||
            strstr(line, sigZygisk.c_str()) ||
            strstr(line, sigShamiko.c_str()) ||
            strstr(line, sigRiru.c_str()) ||
            strstr(line, sigLsposed.c_str()) ||
            strstr(line, sigEdXposed.c_str()) ||
            strstr(line, sigSubstrate.c_str()) ||
            strstr(line, sigCustomRuntime.c_str())) {
            fclose(fp);
            return true;
        }
    }
    fclose(fp);
    return false;
}

static bool isMountInfoCompromised() {
    std::string mountPath = kStrMountInfo.get();
    FILE* fp = fopen(mountPath.c_str(), "r");
    if (!fp) return false;

    std::string sigMagisk = kSigMagisk.get();

    char line[1024];
    while (fgets(line, sizeof(line), fp)) {
        if (strstr(line, sigMagisk.c_str()) || strstr(line, "core/mirror") || strstr(line, "zygisk")) {
            fclose(fp);
            return true;
        }
    }
    fclose(fp);
    return false;
}

static bool isRootHidingPathPresent() {
    std::string p1 = kPathSbinMagisk.get();
    std::string p2 = kPathDataAdbMagisk.get();
    std::string p3 = kPathDataAdbModules.get();

    if (access(p1.c_str(), F_OK) == 0 ||
        access(p2.c_str(), F_OK) == 0 ||
        access(p3.c_str(), F_OK) == 0) {
        return true;
    }
    return false;
}

static bool isRootHidingFrameworkPresent() {
    return isRootHidingInMemory() || isMountInfoCompromised() || isRootHidingPathPresent();
}

static uint32_t calculateCrc32(const uint8_t* data, size_t length) {
    uint32_t crc = 0xFFFFFFFF;
    for (size_t i = 0; i < length; ++i) {
        crc ^= data[i];
        for (int j = 0; j < 8; ++j) {
            crc = (crc >> 1) ^ (0xEDB88320 & (-(crc & 1)));
        }
    }
    return ~crc;
}

static bool isSoIntegrityCompromised() {
    if (!sEnableSoIntegrityCheck) {
        __android_log_print(ANDROID_LOG_WARN, kStrLogTag.get().c_str(),
                            "Peringatan: Pemeriksaan integritas .so dinonaktifkan (placeholder). Harap kalibrasi untuk rilis.");
        return false;
    }

    std::string mapsPath = kStrMaps.get();
    FILE* fp = fopen(mapsPath.c_str(), "r");
    if (!fp) return true;

    std::string soName = kSigSoName.get();
    char line[1024];
    std::string foundPath;

    while (fgets(line, sizeof(line), fp)) {
        if (strstr(line, soName.c_str())) {
            char* slash = strchr(line, '/');
            if (slash) {
                char* newline = strchr(slash, '\n');
                if (newline) *newline = '\0';
                size_t len = strlen(slash);
                while (len > 0 && isspace(static_cast<unsigned char>(slash[len - 1]))) {
                    slash[len - 1] = '\0';
                    len--;
                }
                foundPath = slash;
                break;
            }
        }
    }
    fclose(fp);

    if (foundPath.empty()) {
        return true;
    }

    int fd = open(foundPath.c_str(), O_RDONLY);
    if (fd < 0) return true;

    uint8_t buffer[4096];
    ssize_t bytesRead = read(fd, buffer, sizeof(buffer));
    close(fd);

    if (bytesRead < 4096) {
        return true;
    }

    uint32_t calculatedCrc = calculateCrc32(buffer, static_cast<size_t>(bytesRead));
    if (calculatedCrc != kExpectedSoCrc32) {
        return true;
    }

    return false;
}

static bool isFlutterEngineMemoryTampered() {
    std::string path = kStrMaps.get();
    FILE* fp = fopen(path.c_str(), "r");
    if (!fp) return false;

    char line[1024];
    while (fgets(line, sizeof(line), fp)) {
        if (strstr(line, "libflutter.so") || strstr(line, "libapp.so")) {
            char* perm = strchr(line, ' ');
            if (perm) {
                perm++;
                // Jika libflutter.so atau libapp.so memiliki izin write dan execute (rwxp)
                // Ini indikasi bahwa Frida Memory.protect / patchCode digunakan untuk membypass verifikasi SSL BoringSSL
                if (strncmp(perm, "rwxp", 4) == 0) {
                    fclose(fp);
                    return true;
                }
            }
        }
    }
    fclose(fp);
    return false;
}

static bool checkAllSecurityThreats() {
    return isTracerPresent() ||
           isFridaInMemory() ||
           isRwxMemoryPresent() ||
           isFridaPortOpen() ||
           isFridaDbusPortOpen() ||
           isInlineHookPresent() ||
           isFridaThreadRunning() ||
           isFridaPipePresent() ||
           isRootHidingFrameworkPresent() ||
           isFlutterEngineMemoryTampered() ||
           isSoIntegrityCompromised();
}

static bool checkMapsAndMountThreats() {
    return isFridaInMemory() ||
           isRwxMemoryPresent() ||
           isRootHidingInMemory() ||
           isMountInfoCompromised() ||
           isFlutterEngineMemoryTampered() ||
           isSoIntegrityCompromised();
}

static bool checkNetworkAndProcessThreats() {
    return isTracerPresent() ||
           isFridaPortOpen() ||
           isFridaDbusPortOpen() ||
           isInlineHookPresent() ||
           isFridaThreadRunning() ||
           isFridaPipePresent();
}

static std::atomic<bool> sNativeSecurityStarted{false};

static void initNativeSecurity() {
    if (sNativeSecurityStarted.exchange(true)) {
        return;
    }
    // Catatan: Pada Android modern, ptrace(PTRACE_TRACEME) diblokir oleh SECCOMP/SELinux
    // untuk aplikasi untrusted (mengembalikan -1 / EPERM), sehingga tidak boleh digunakan
    // sebagai indikator kompromi keamanan.
    // Pemeriksaan berkala didelegasikan ke Dart NativeSecurityService.startPeriodicIntegrityCheck()
    // yang memanggil isSecurityCompromised() secara aman dengan penanganan exception & logging.
}

__attribute__((constructor))
void onNativeLoad() {
    initNativeSecurity();
}

extern "C" JNIEXPORT jboolean JNICALL
Java_com_maulana_boilerplate2026_boilerplates_MainActivity_isSecurityCompromised(JNIEnv* /* env */, jobject /* this */) {
    return static_cast<jboolean>(checkAllSecurityThreats());
}

extern "C" JNIEXPORT void JNICALL
Java_com_maulana_boilerplate2026_boilerplates_MainActivity_killProcessNative(JNIEnv* /* env */, jobject /* this */) {
    killCurrentProcess();
}

extern "C" JNIEXPORT jstring JNICALL
Java_com_maulana_boilerplate2026_boilerplates_MainActivity_securityChallenge(
    JNIEnv* env,
    jobject /* this */,
    jstring nonce,
    jlong timestamp
) {
    if (!nonce) return env->NewStringUTF("");

    const char* nonceChars = env->GetStringUTFChars(nonce, nullptr);
    if (!nonceChars) return env->NewStringUTF("");

    std::string nonceStr(nonceChars);
    env->ReleaseStringUTFChars(nonce, nonceChars);

    std::string secretKey = kChallengeSecretKey.get();
    uint64_t ts = static_cast<uint64_t>(timestamp);

    std::string hexResponse;
    hexResponse.reserve(nonceStr.length() * 2);

    for (size_t i = 0; i < nonceStr.length(); ++i) {
        uint8_t k = static_cast<uint8_t>(secretKey[i % secretKey.length()]);
        uint8_t tsByte = static_cast<uint8_t>((ts >> ((i % 8) * 8)) & 0xFF);
        uint8_t b = static_cast<uint8_t>(nonceStr[i]) ^ k ^ tsByte;

        b = static_cast<uint8_t>((b << 3) | (b >> 5));

        char hexBuf[3];
        snprintf(hexBuf, sizeof(hexBuf), "%02x", b);
        hexResponse += hexBuf;
    }

    return env->NewStringUTF(hexResponse.c_str());
}

extern "C" __attribute__((visibility("default"))) __attribute__((used))
bool checkNativeSecurityFFI() {
    return checkAllSecurityThreats();
}

extern "C" __attribute__((visibility("default"))) __attribute__((used))
void killProcessNativeFFI() {
    killCurrentProcess();
}

extern "C" __attribute__((visibility("default"))) __attribute__((used))
int securityChallengeFFI(const char* nonce, int64_t timestamp, char* outBuffer, int maxBufferLen) {
    if (!nonce || !outBuffer || maxBufferLen <= 0) return 0;
    std::string secretKey = kChallengeSecretKey.get();
    uint64_t ts = static_cast<uint64_t>(timestamp);
    size_t nonceLen = strlen(nonce);
    if (maxBufferLen < static_cast<int>(nonceLen * 2 + 1)) return 0;

    for (size_t i = 0; i < nonceLen; ++i) {
        uint8_t k = static_cast<uint8_t>(secretKey[i % secretKey.length()]);
        uint8_t tsByte = static_cast<uint8_t>((ts >> ((i % 8) * 8)) & 0xFF);
        uint8_t b = static_cast<uint8_t>(nonce[i]) ^ k ^ tsByte;

        b = static_cast<uint8_t>((b << 3) | (b >> 5));

        snprintf(outBuffer + (i * 2), 3, "%02x", b);
    }
    outBuffer[nonceLen * 2] = '\0';
    return 1;
}

static constexpr auto kMainActivityClass = makeObf("com/maulana/boilerplate2026/boilerplates/MainActivity");
static constexpr auto kMethodCompromised = makeObf("isSecurityCompromised");
static constexpr auto kSigCompromised = makeObf("()Z");
static constexpr auto kMethodKill = makeObf("killProcessNative");
static constexpr auto kSigKill = makeObf("()V");
static constexpr auto kMethodChallenge = makeObf("securityChallenge");
static constexpr auto kSigChallenge = makeObf("(Ljava/lang/String;J)Ljava/lang/String;");

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM* vm, void* /* reserved */) {
    JNIEnv* env = nullptr;
    if (vm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) != JNI_OK) {
        return JNI_ERR;
    }

    std::string className = kMainActivityClass.get();
    jclass clazz = env->FindClass(className.c_str());
    if (clazz != nullptr) {
        std::string mCompromised = kMethodCompromised.get();
        std::string sCompromised = kSigCompromised.get();
        std::string mKill = kMethodKill.get();
        std::string sKill = kSigKill.get();
        std::string mChallenge = kMethodChallenge.get();
        std::string sChallenge = kSigChallenge.get();

        JNINativeMethod methods[] = {
            {const_cast<char*>(mCompromised.c_str()), const_cast<char*>(sCompromised.c_str()), reinterpret_cast<void*>(Java_com_maulana_boilerplate2026_boilerplates_MainActivity_isSecurityCompromised)},
            {const_cast<char*>(mKill.c_str()), const_cast<char*>(sKill.c_str()), reinterpret_cast<void*>(Java_com_maulana_boilerplate2026_boilerplates_MainActivity_killProcessNative)},
            {const_cast<char*>(mChallenge.c_str()), const_cast<char*>(sChallenge.c_str()), reinterpret_cast<void*>(Java_com_maulana_boilerplate2026_boilerplates_MainActivity_securityChallenge)}
        };

        env->RegisterNatives(clazz, methods, sizeof(methods) / sizeof(methods[0]));
        env->DeleteLocalRef(clazz);
    }

    initNativeSecurity();
    return JNI_VERSION_1_6;
}