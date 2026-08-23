# src/race_engine.py
import time

class QuantumAdversary:
    def __init__(self, logical_qubits):
        # 2026 threshold: ~1,200 qubits for ECDLP break in 9 minutes.
        # We map qubits to time using a polynomial O(n^3) approximation.
        self.qubits = logical_qubits
        self.base_time = 540  # 9 minutes in seconds for 1,200 qubits
        
    def estimate_attack_time(self):
        # Scale factor based on cubic complexity (Shor's algorithm)
        scale = (self.qubits / 1200) ** 3
        return self.base_time * scale

class MempoolRace:
    BLOCK_INTERVAL = 600  # 10 minutes
    
    def __init__(self, qubits):
        self.adversary = QuantumAdversary(qubits)
        self.tx_broadcast_time = 0
        self.attack_finished = False
        self.rbf_broadcast_time = 0
        
    def start_race(self, tx_broadcast_timestamp):
        self.tx_broadcast_time = tx_broadcast_timestamp
        attack_duration = self.adversary.estimate_attack_time()
        self.attack_finished = tx_broadcast_timestamp + attack_duration
        
        print(f"[SIM] TX exposed with P2PK. Quantum solver active.")
        print(f"[SIM] Hardware: {self.adversary.qubits} logical qubits")
        print(f"[SIM] Key derivation ETA: {attack_duration:.1f}s")
        
        # Race condition check
        if self.attack_finished < self.tx_broadcast_time + self.BLOCK_INTERVAL:
            self.rbf_broadcast_time = self.attack_finished
            print(f"[CRITICAL] Key derived in {attack_duration:.1f}s. RBF broadcast initiated!")
            print(f"[CRITICAL] Funds siphoned before block confirmation at {self.BLOCK_INTERVAL}s.")
            return True
        else:
            print(f"[SAFE] Block confirmed at {self.BLOCK_INTERVAL}s before quantum ETA ({attack_duration:.1f}s).")
            return False

if __name__ == "__main__":
    for qubits in [1200, 2000]:
        print(f"\n--- Testing with {qubits} qubits ---")
        race = MempoolRace(qubits)
        race.start_race(time.time())
