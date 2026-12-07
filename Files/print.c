
#include <stdio.h>
#include <string.h>
#include "ARMCM4.h"

void printFloat(int a)
{
    float a1;
    char Msg1[64];
    char *ptr;

    memcpy(&a1, &a, sizeof(a1));
    snprintf(Msg1, sizeof(Msg1), "%.9f", a1);

    ptr = Msg1;

    while (*ptr != '\0')
    {
        ITM_SendChar(*ptr);
        ++ptr;
    }

    ITM_SendChar(',');
    ITM_SendChar('\n');
}
