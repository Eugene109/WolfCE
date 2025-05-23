#ifndef RAYCAST_H
#define RAYCAST_H

#include <graphx.h>

#include "fixed.h"

#ifdef __cplusplus
extern "C" {
#endif

struct HitInfo {
    int distX;
    int distY;
    char wallType;
};

void raycast_asm(fixed playerX, fixed playerY, fixed rayX, fixed rayY, int *distX, int *distY, uint8_t *texCoord,
                 char *texType, void *x_walls_ptr, int flipTexCoord);

void raycast_q2_xy(fixed playerX, fixed playerY, fixed rayX, fixed rayY, int *distX, int *distY, uint8_t *texCoord,
                   char *texType, void *x_walls_ptr, int flipTexCoord);
void raycast_q3_xy(fixed playerX, fixed playerY, fixed rayX, fixed rayY, int *distX, int *distY);

// void neg_nop_x_1();
// void nop_neg_y_1();
// void inc_bc_nop();
// void inc_dec_ix_iy_1();
// void inc_dec_ix_iy_2();
// void inc_dec_ix_iy_3();
// void neg_nop_y_1();
// void neg_nop_x_2();

void set_q1();
void set_q2();
void set_q3();
void set_q4();

void x_walls_q1();
void y_walls_q1();
void y_walls_transposed_q1();
void x_walls_transposed_q1();
// void x_walls_q2();
// void y_walls_q2();
// void y_walls_transposed_q2();
// void x_walls_transposed_q2();
// void x_walls_q3();
// void y_walls_q3();
// void y_walls_transposed_q3();
// void x_walls_transposed_q3();
// void x_walls_q4();
// void y_walls_q4();
// void y_walls_transposed_q4();
// void x_walls_transposed_q4();

void door_states();

void set_door_state(char name, int state);

const int MAP_SIZE = 16;

// const uint8_t neg[] = {0xED, 0x44};
// const uint8_t nop_scf[] = {0x00, 0x37};
// const uint8_t inc_bc[] = {0x03};
// const uint8_t nop[] = {0x00};
// const uint8_t inc_ix_inc_iy[] = {0xDD, 0x23, 0xFD, 0x23};
// const uint8_t inc_ix_inc_iy[] = {0xDD, 0x23, 0xFD, 0x23};

void raycast(fixed playerX, fixed playerY, fixed rayX, fixed rayY, int *distX, int *distY, uint8_t *texCoord,
             char *texType) {
    if (rayY > 0) {
        if (rayX > 0) {
            if (rayX > rayY) {

                // raycast_asm(playerX, playerY, rayX, rayY, distX, distY, texCoord, texType, (void *)&x_walls_q1,
                // false); raycast_q1_xy(playerX, playerY, (rayX), rayY, distX, distY); *texCoord = 0; *texType = 'A';

                set_q1();
                raycast_q2_xy(playerX, playerY, rayX, rayY, distX, distY, texCoord, texType, (void *)&x_walls_q1, true);

            } else {
                // raycast_asm(playerY, playerX, rayY, rayX, distY, distX, texCoord, texType,
                //             (void *)&y_walls_transposed_q1, false);
                set_q1();
                raycast_q2_xy(playerY, playerX, rayY, rayX, distY, distX, texCoord, texType,
                              (void *)&y_walls_transposed_q1, true);
            }
        } else {
            if (-1 * rayX > rayY) {
                // raycast_asm(playerX, playerY, -1 * (rayX), rayY, distX, distY, texCoord, texType, (void
                // *)&x_walls_q1,
                //             true);
                set_q2();
                raycast_q2_xy(playerX, playerY, -1 * (rayX), rayY, distX, distY, texCoord, texType, (void *)&x_walls_q1,
                              true);
                // *texCoord = 0;
                // *texType = 'A';

            } else {
                // raycast_asm(playerY, (MAP_SIZE << SHIFT) - playerX, rayY, -1 * (rayX), distY, distX, texCoord,
                // texType,
                //             (void *)&y_walls_transposed_q2, true);

                set_q4();
                raycast_q2_xy(playerY, playerX, rayY, -1 * rayX, distY, distX, texCoord, texType,
                              (void *)&y_walls_transposed_q1, true);
                // raycast_q2_xy(playerX, playerY, -1 * (rayX), rayY, distX, distY, texCoord, texType,
                //               (void *)&y_walls_transposed_q4, true);
            }
            *distX = (*distX) * -1;
            // *texCoord = (*texCoord) * -1;
        }
    } else {
        if (rayX > 0) {
            if (rayX > -1 * rayY) {
                set_q4();
                raycast_q2_xy(playerX, playerY, rayX, -1 * (rayY), distX, distY, texCoord, texType, (void *)&x_walls_q1,
                              false);
            } else {
                // raycast_asm((MAP_SIZE << SHIFT) - playerY, playerX, -1 * (rayY), rayX, distY, distX, texCoord,
                // texType,
                //             (void *)&y_walls_transposed_q4, true);

                set_q2();
                raycast_q2_xy(playerY, playerX, -1 * rayY, rayX, distY, distX, texCoord, texType,
                              (void *)&y_walls_transposed_q1, true);
            }
            // *texCoord = (*texCoord) * -1;
        } else {
            if (rayX < rayY) { // -x>-y
                // raycast_asm((MAP_SIZE << SHIFT) - playerX, (MAP_SIZE << SHIFT) - playerY, -1 * (rayX), -1 * (rayY),
                //             distX, distY, texCoord, texType, (void *)&x_walls_q3, false);
                // raycast_q3_xy(playerX, playerY, -1 * (rayX), -1 * (rayY), distX, distY);
                // *texCoord = 0;
                // *texType = 'A';

                set_q3();
                raycast_q2_xy(playerX, playerY, -1 * (rayX), -1 * (rayY), distX, distY, texCoord, texType,
                              (void *)&x_walls_q1, false);

            } else {
                // raycast_asm((MAP_SIZE << SHIFT) - playerY, (MAP_SIZE << SHIFT) - playerX, -1 * (rayY), -1 * (rayX),
                //             distY, distX, texCoord, texType, (void *)&y_walls_transposed_q3, false);
                set_q3();
                raycast_q2_xy(playerY, playerX, -1 * rayY, -1 * rayX, distY, distX, texCoord, texType,
                              (void *)&y_walls_transposed_q1, true);
            }
            *distX = (*distX) * -1;
        }
        *distY = (*distY) * -1;
    }
}

#ifdef __cplusplus
};
#endif

#endif