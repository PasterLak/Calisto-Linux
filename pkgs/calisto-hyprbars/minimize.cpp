#define WLR_USE_UNSTABLE

#include <any>
#include <array>
#include <chrono>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <sstream>
#include <string>
#include <unordered_map>
#include <vector>

#define private public
#include <hyprland/src/desktop/view/window/WaylandBackend.hpp>
#include <hyprland/src/protocols/XDGShell.hpp>
#undef private

#include <hyprland/src/Compositor.hpp>
#include <hyprland/src/desktop/state/WindowState.hpp>
#include <hyprland/src/desktop/view/window/Window.hpp>
#include <hyprland/src/event/EventBus.hpp>
#include <hyprland/src/layout/LayoutManager.hpp>
#include <hyprland/src/layout/supplementary/DragController.hpp>
#include <hyprland/src/managers/eventLoop/EventLoopManager.hpp>
#include <hyprland/src/plugins/PluginAPI.hpp>

using namespace Desktop::View;

struct SWatched {
    PHLWINDOWREF        window;
    CHyprSignalListener request;
};

static std::vector<SWatched>            watched;
static std::vector<CHyprSignalListener> events;
static PHLWINDOWREF                     dragged;

APICALL EXPORT std::string PLUGIN_API_VERSION() {
    return HYPRLAND_API_VERSION;
}

static void announce(PHLWINDOW window) {
    auto* backend = dynamic_cast<CWaylandBackend*>(&window->backend());
    if (!backend)
        return;
    const auto SURFACE = backend->m_resource.lock();
    if (!SURFACE)
        return;
    const auto TOPLEVEL = SURFACE->m_toplevel.lock();
    if (!TOPLEVEL || !TOPLEVEL->m_resource || TOPLEVEL->m_resource->version() < 5)
        return;
    std::array<uint32_t, 3> can = {XDG_TOPLEVEL_WM_CAPABILITIES_FULLSCREEN, XDG_TOPLEVEL_WM_CAPABILITIES_MAXIMIZE, XDG_TOPLEVEL_WM_CAPABILITIES_MINIMIZE};
    wl_array                list = {.size = sizeof(can), .alloc = 0, .data = can.data()};
    TOPLEVEL->m_resource->sendWmCapabilities(&list);
}

static void watch(PHLWINDOW window) {
    if (!window)
        return;
    std::erase_if(watched, [&](const auto& w) { return !w.window || w.window.lock() == window; });
    announce(window);
    PHLWINDOWREF ref = window;
    watched.push_back({ref, window->backend().m_events.stateRequest.listen([ref](const SBackendStateRequest& request) {
                           const auto WINDOW = ref.lock();
                           if (WINDOW && WINDOW->mapped() && request.minimized.value_or(false))
                               Event::bus()->m_events.window.minimize.emit(WINDOW, true);
                       })});
}

static void dragMoved() {
    const auto& DRAG   = g_layoutManager->dragController();
    const auto  TARGET = DRAG->target();
    if (TARGET && DRAG->mode() == MBIND_MOVE)
        dragged = TARGET->window();
}

static void dragEnded() {
    const auto WINDOW = dragged.lock();
    dragged.reset();
    if (!WINDOW)
        return;
    const auto CODE = std::format("require('calisto').dropped('address:0x{:x}')", reinterpret_cast<uintptr_t>(WINDOW.get()));
    g_pEventLoopManager->doLater([CODE] { HyprlandAPI::invokeHyprctlCommand("eval", CODE); });
}

APICALL EXPORT PLUGIN_DESCRIPTION_INFO PLUGIN_INIT(HANDLE handle) {
    if (std::string{__hyprland_api_get_hash()} != __hyprland_api_get_client_hash())
        throw std::runtime_error("[calisto-minimize] version mismatch");
    events.push_back(Event::bus()->m_events.window.create.listen([](PHLWINDOW w) { watch(w); }));
    events.push_back(Event::bus()->m_events.window.openEarly.listen([](PHLWINDOW w) { watch(w); }));
    events.push_back(g_layoutManager->dragController()->m_events.motion.listen([] { dragMoved(); }));
    events.push_back(g_layoutManager->dragController()->m_events.ended.listen([] { dragEnded(); }));
    for (const auto& w : Desktop::windowState()->windows())
        watch(w);
    return {"calisto-minimize", "Passes minimize requests and finished drags on to the config", "Calisto", "1.0"};
}

APICALL EXPORT void PLUGIN_EXIT() {
    events.clear();
    watched.clear();
}
