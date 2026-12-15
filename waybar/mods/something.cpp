#include <iostream>
#include <chrono>
#include <thread>
#include <iomanip>
#include <atomic>
#include <fstream>
#include <cstring>
#include <unistd.h>
#include <sys/stat.h>
#include <fcntl.h>

std::atomic<bool> counting(false);
std::atomic<bool> running(true);
std::ofstream output_file;

void start_counting() {
    auto start_time = std::chrono::steady_clock::now();

    while (running.load()) {
        if (counting.load()) {
            auto current_time = std::chrono::steady_clock::now();
            auto elapsed_time = std::chrono::duration_cast<std::chrono::milliseconds>(current_time - start_time).count();

            int minutes = elapsed_time / 60000;
            int seconds = (elapsed_time / 1000) % 60;
            int milliseconds = elapsed_time % 1000;

            output_file.seekp(0);
            output_file << std::setw(2) << std::setfill('0') << minutes << ":"
                        << std::setw(2) << std::setfill('0') << seconds << "."
                        << std::setw(3) << std::setfill('0') << milliseconds << std::flush;

            std::this_thread::sleep_for(std::chrono::milliseconds(100));
        } else {
            std::this_thread::sleep_for(std::chrono::milliseconds(100));
        }
    }
}

void handle_commands(const char* pipe_name) {
    char buffer[256];
    while (running.load()) {
        int pipe_fd = open(pipe_name, O_RDONLY);
        if (pipe_fd == -1) {
            std::cerr << "Error opening named pipe.\n";
            break;
        }

        int bytes_read = read(pipe_fd, buffer, sizeof(buffer) - 1);
        close(pipe_fd);

        if (bytes_read > 0) {
            buffer[bytes_read] = '\0';
            if (std::strcmp(buffer, "start\n") == 0) {
                counting.store(true);
                std::cout << "Counting started...\n";
            } else if (std::strcmp(buffer, "stop\n") == 0) {
                counting.store(false);
                std::cout << "Counting stopped.\n";
            } else if (std::strcmp(buffer, "quit\n") == 0) {
                running.store(false);
                std::cout << "Service stopping...\n";
            }
        }
    }
}

int main() {
    const char* pipe_name = "/tmp/timer_fifo";
    if (mkfifo(pipe_name, 0666) == -1) {
        std::cerr << "Error creating named pipe.\n";
        return 1;
    }

    output_file.open("/tmp/timer_output.txt", std::ios::out | std::ios::trunc);
    if (!output_file) {
        std::cerr << "Error opening /tmp/timer_output.txt for writing.\n";
        return 1;
    }

    std::thread counting_thread(start_counting);

    handle_commands(pipe_name);

    running.store(false);
    counting.store(false);
    counting_thread.join();
    output_file.close();
    unlink(pipe_name);

    return 0;
}

