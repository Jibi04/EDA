import numpy as np

def zscore(x: np.ndarray):
    mean = x.sum() / x.size
    std = x.std() or 1

    return (x - mean) / std