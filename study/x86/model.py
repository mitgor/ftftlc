"""Use the original trace-based timing model, including repeat counts."""

import measure
from ia32 import model

model.D = measure.D
model.LABELS = measure.LABELS
if __name__ == "__main__":
    model.main()
