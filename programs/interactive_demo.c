#define LED_REG (*(volatile unsigned int *)0x80000000)
#define GPIO_IN (*(volatile unsigned int *)0x80000030)

int fib(int n) {
    int a = 0, b = 1;
    for (int i = 0; i < n; i++) {
        int temp = a + b;
        a = b;
        b = temp;
    }
    return a;
}

int main() {
    unsigned int prev_btns = 0;
    unsigned int count = 0;
    unsigned int n = 0;
    unsigned int fib_idx = 1;
    unsigned int scan_pos = 0;
    unsigned int show_fib = 0;

    while (1) {
        unsigned int raw = GPIO_IN;
        unsigned int mode = (raw >> 3) & 0x3; // SW1:SW0
        unsigned int btns = raw & 0x7;        // BTN3:BTN1

        unsigned int rising = btns & (~prev_btns);
        prev_btns = btns;

        switch (mode) {
            case 0x0: {
                LED_REG = fib(fib_idx);
                fib_idx++;
                if (fib_idx > 7) fib_idx = 1;
                for (volatile int d = 0; d < 1200000; d++) {
                    /*
                        The only reason we can't just write if (mode != 0) inside the for loop is that mode is a 
                        plain local variable calculated before the switch, so it wouldn't refresh while the loop 
                        is waiting. Re-reading ((GPIO_IN >> 3) & 0x3) hits the volatile hardware address directly 
                        to catch your switch flip immediately!
                    */
                   if (((GPIO_IN >> 3) & 0x3) != 0) break;
                }
                break;
            }

            case 0x1: {
                if (rising & 0x1) count++;
                if (rising & 0x2) count--;
                if (rising & 0x4) count = 0;
                LED_REG = count & 0xF;
                break;
            }

            case 0x2: {
                if (scan_pos < 4) {
                    LED_REG = (1 << scan_pos);
                } else {
                    LED_REG = (8 >> (scan_pos - 3));
                }
                scan_pos++;
                if (scan_pos >= 6) scan_pos = 0;
                for (volatile int d = 0; d < 400000; d++) {
                    if (((GPIO_IN >> 3) & 0x3) != 2) break;
                }
                break;
            }

            case 0x3: {
                if ((rising & 0x1) && (n < 7)) { n++; show_fib = 0; }
                if ((rising & 0x2) && (n > 0)) { n--; show_fib = 0; }
                if (rising & 0x4) { show_fib = 1; }
                LED_REG = show_fib ? fib(n) : n;
                break;
            }
        }
    }
}