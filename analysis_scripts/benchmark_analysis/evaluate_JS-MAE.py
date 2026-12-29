import sys
import numpy as np
from scipy.stats import entropy

filename = sys.argv[1]
t = np.loadtxt(filename, delimiter=",", dtype=float)

# Predicted and true relative abundances
prediction = t[0]
real = t[1]


def JS_divergence(P, Q):
    M = (P + Q) / 2
    return 0.5 * entropy(P, M) + 0.5 * entropy(Q, M)


print("JS =", JS_divergence(prediction, real))
print("MAE =", np.mean(np.abs(prediction - real)))
