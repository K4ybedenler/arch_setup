#include <iostream>
#include <fstream>
#include <cstdlib>  // For system()

int main() {
    std::string iconFilePath = "/home/kay/.config/waybar/icon_state.txt";
    std::ifstream infile(iconFilePath);
    std::string currentIcon;
    
    if (infile.is_open()) {
        infile >> currentIcon;
        infile.close();
    }

    std::ofstream outfile(iconFilePath);
    if (currentIcon == "icon1") {
        outfile << "icon2";
    } else {
        outfile << "icon1";
    }
    outfile.close();

    // Notify Waybar to reload the module
    std::system("pkill -USR1 waybar");

    return 0;
}

