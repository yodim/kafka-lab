import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("avg_results_1node.csv")

# Listeners to plot separately
listeners = df["listener"].unique()

# ---------- THROUGHPUT ----------
plt.figure(figsize=(10, 6))
for listener in listeners:
    subset = df[df["listener"] == listener]
    plt.plot(subset["sizeB"], subset["throughputMBs"], marker='o', label=listener)

plt.title("Throughput vs Message Size (Single Node)")
plt.xlabel("Message Size (bytes)")
plt.ylabel("Throughput (MB/s)")
plt.legend()
plt.grid(True)
plt.savefig("throughput.png")     # SAVE INSTEAD OF SHOW
plt.close()


# ---------- RECORDS PER SECOND ----------
plt.figure(figsize=(10, 6))
for listener in listeners:
    subset = df[df["listener"] == listener]
    plt.plot(subset["sizeB"], subset["recsPerSec"], marker='o', label=listener)

plt.title("Records/sec vs Message Size (Single Node)")
plt.xlabel("Message Size (bytes)")
plt.ylabel("Records/sec")
plt.legend()
plt.grid(True)
plt.savefig("records_per_sec.png")
plt.close()


# ---------- AVG LATENCY ----------
plt.figure(figsize=(10, 6))
for listener in listeners:
    subset = df[df["listener"] == listener]
    plt.plot(subset["sizeB"], subset["avg"], marker='o', label=listener)

plt.title("Average Latency vs Message Size (Single Node)")
plt.xlabel("Message Size (bytes)")
plt.ylabel("Avg Latency (ms)")
plt.legend()
plt.grid(True)
plt.savefig("avg_latency.png")
plt.close()

print("Graphs generated: throughput.png, records_per_sec.png, avg_latency.png")
