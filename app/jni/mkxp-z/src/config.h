/*
 ** config.h
 **
 ** This file is part of mkxp.
 **
 ** Copyright (C) 2013 Jonas Kulla <Nyocurio@gmail.com>
 **
 ** mkxp is free software: you can redistribute it and/or modify
 ** it under the terms of the GNU General Public License as published by
 ** the Free Software Foundation, either version 2 of the License, or
 ** (at your option) any later version.
 **
 ** mkxp is distributed in the hope that it will be useful,
 ** but WITHOUT ANY WARRANTY; without even the implied warranty of
 ** MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 ** GNU General Public License for more details.
 **
 ** You should have received a copy of the GNU General Public License
 ** along with mkxp.  If not, see <http://www.gnu.org/licenses/>.
 */

#ifndef CONFIG_H
#define CONFIG_H

#include "util/json5pp.hpp"

#include <set>
#include <string>
#include <vector>

struct Config {
    // Used for sending the JSON data to Ruby as System::CONFIG
    json5pp::value raw;
    
    int rgssVersion;
    
    bool debugMode;
    bool winConsole;
    bool preferMetalRenderer;
    bool printFPS;
    
    bool winResizable;
    bool fullscreen;
    bool fixedAspectRatio;
    bool smoothScaling;
    bool vsync;
    
    int defScreenW;
    int defScreenH;
    std::string windowTitle;
    
    int fixedFramerate;
    bool frameSkip;
    bool syncToRefreshrate;
    
    bool solidFonts;
    
    bool subImageFix;
    bool enableBlitting;
    int maxTextureSize;
    
    struct {
        bool active;
        bool lastMileScaling;
    } integerScaling;

    /* Run the MMPX 2x upscaler before the final blit. Fully independent
     * of integerScaling: the intermediate buffer is always exactly 2x the
     * canvas, so it works on any screen resolution. */
    bool hdUpscale;

    /* Use the sharp-bilinear shader for the final canvas -> window blit
     * instead of plain nearest. Nearest only reads correctly at integer
     * scale factors; a 853x480 canvas on a 1080p screen is 2.74x, where it
     * makes neighbouring pixels different widths and every edge jitters. */
    bool hdSharpFinal;

    /* User-facing sharpness for the final blit, in [-1, 1]. 0 leaves the
     * resampling filter untouched. The filter has to spread every edge
     * over a non-integer number of screen pixels (1.5x on a 1280x720
     * window), which is what reads as "soft"; positive values add back
     * edge contrast (unsharp mask against a one-texel low pass), negative
     * values blend toward the plain low pass. Applied in the same pass as
     * the blit, normalised to the scale factor, so it looks the same on
     * a downscale (emulator) and an upscale (phone) window. */
    float hdSharpen;

    /* Global logical -> physical scale factor for the whole 2D layer.
     * 1 = original behaviour. 2 = every Bitmap is allocated at twice the
     * logical size, every coordinate handed in from Ruby is doubled on the
     * way in and halved on the way out, and the canvas is twice as large.
     * Ruby scripts keep working in 640x480 space and never see the factor. */
    int hdScale;

    /* Font point size multiplier applied when rasterising glyphs. Normally
     * equal to hdScale, but kept separate so text can be sharpened
     * independently while the rest of the layer is still at 1x. */
    int hdFontScale;
    
    std::string gameFolder;
    bool manualFolderSelect;
    
    bool anyAltToggleFS;
    bool enableReset;
    bool enableSettings;
    bool allowSymlinks;
    bool pathCache;
    
    std::string dataPathOrg;
    std::string dataPathApp;
    
    std::string iconPath;
    std::string execName;
    std::string titleLanguage;
    
    struct {
        std::string soundFont;
        bool chorus;
        bool reverb;
    } midi;
    
    struct {
        int sourceCount;
    } SE;
    
    bool useScriptNames;
    
    std::string customScript;
    
    std::vector<std::string> launchArgs;
    std::vector<std::string> preloadScripts;
    std::vector<std::string> rtps;
    
    std::vector<std::string> fontSubs;
    
    std::vector<std::string> rubyLoadpaths;
    
    /* Editor flags */
    struct {
        bool debug;
        bool battleTest;
    } editor;
    
    /* Game INI contents */
    struct {
        std::string scripts;
        std::string title;
    } game;
    
    // JIT Options
    struct {
        bool enabled;
        int verboseLevel;
        int maxCache;
        int minCalls;
    } jit;
    
    // Keybinding action name mappings
    struct {
        std::string a;
        std::string b;
        std::string c;
        
        std::string x;
        std::string y;
        std::string z;
        
        std::string l;
        std::string r;
    } kbActionNames;
    
    std::string userConfPath;
    
    /* Internal */
    std::string customDataPath;
    
    Config();
    
    void read(int argc, char *argv[]);
    void readGameINI();
};

#endif // CONFIG_H
