#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main() {
    int block_countdown = 10; // Simulated block window seconds
    int quantum_progress = 0;

    printf("--- MEMPOOL RACE SIMULATOR ---\n");
    printf("Transaction broadcasted. Quantum attack initiated...\n\n");

    while (block_countdown > 0) {
        // Quantum solver ticks faster based on assumed power
        quantum_progress += 25; 

        printf("Block Confirmation in: %ds | Quantum Derivation: %d%%\n", 
            block_countdown, quantum_progress > 100 ? 100 : quantum_progress);

        if (quantum_progress >= 100) {
            printf("\n[!] CRITICAL: Private key derived! RBF transaction broadcasted.\n");
            printf("[X] Result: Adversary stole the funds before block %d.\n", block_countdown);
            return 0;
        }

        block_countdown--;
        sleep(1);
    }

    printf("\n[✔] SUCCESS: Block mined! Transaction confirmed safely.\n");
    return 0;
}
