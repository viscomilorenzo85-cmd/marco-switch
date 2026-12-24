#define TESLA_INIT_IMPL
#include <tesla.hpp>

class FrameOverlay : public tsl::Gui {
public:
    FrameOverlay() {}

    virtual tsl::elm::Element* createUI() override {
        auto customDrawer = new tsl::elm::CustomDrawer([](tsl::gfx::Renderer *renderer, s32 x, s32 y, s32 w, s32 h) {
            renderer->clearScreen();

            tsl::Color black = { 0x0, 0x0, 0x0, 0xF };
            // Borde superior (41 px)
            renderer->drawRect(0, 0, 1280, 41, black);
            // Borde inferior (41 px)
            renderer->drawRect(0, 679, 1280, 41, black);
            // Borde izquierdo (73 px)
            renderer->drawRect(0, 41, 73, 638, black);
            // Borde derecho (73 px)
            renderer->drawRect(1207, 41, 73, 638, black);
        });

        customDrawer->setBoundaries(0, 0, 1280, 720);
        return customDrawer;
    }

    virtual bool handleInput(u64 keysDown, u64 keysHeld, const HidTouchState &touchPos, HidAnalogStickState joyStickPosLeft, HidAnalogStickState joyStickPosRight) override {
        if ((keysHeld & HidNpadButton_L) && (keysHeld & HidNpadButton_R) && (keysDown & HidNpadButton_Down)) {
            tsl::goBack();
            return true;
        }
        return false;
    }
};

class SwitchOgOverlay : public tsl::Overlay {
public:
    virtual void initServices() override {
        tsl::hlp::requestForeground(false);
    }
    virtual void exitServices() override {}
    virtual std::unique_ptr<tsl::Gui> loadInitialGui() override {
        return initially<FrameOverlay>();
    }
};

int main(int argc, char **argv) {
    // Establecer pantalla completa ANTES de iniciar el bucle de Tesla/Ultrahand
    tsl::cfg::FramebufferWidth = 1280;
    tsl::cfg::FramebufferHeight = 720;
    tsl::cfg::LayerWidth = 1280;
    tsl::cfg::LayerHeight = 720;
    
    return tsl::loop<SwitchOgOverlay>(argc, argv);
}
