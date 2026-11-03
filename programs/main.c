// Software multiplication (since RV32I base has no hardware 'mul' instruction)
int multiply(int a, int b) {
    int res = 0;
    while (b > 0) {
        if (b & 1) res += a;
        a <<= 1;
        b >>= 1;
    }
    return res;
}

// Compute Fibonacci sequence iteratively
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
    // 7th Fibonacci number = 13 (0, 1, 1, 2, 3, 5, 8, 13)
    int f = fib(7);

    // Compute 13 * 10 = 130 (hex: 0x00000082)
    int total = multiply(f, 10);

    return total; // Return value is stored in x10 (a0) and x15!
}
