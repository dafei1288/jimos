#ifndef KEYBOARD_H
#define KEYBOARD_H

#include "types.h"

// Keyboard ports
#define KEYBOARD_DATA_PORT    0x60
#define KEYBOARD_STATUS_PORT  0x64
#define KEYBOARD_COMMAND_PORT 0x64

// Keyboard buffer size
#define KEYBOARD_BUFFER_SIZE 256

// Function declarations
void keyboard_init(void);
void keyboard_handler(void);
bool keyboard_has_input(void);
char keyboard_getchar(void);
void keyboard_readline(char* buffer, int max_len);

#endif // KEYBOARD_H
