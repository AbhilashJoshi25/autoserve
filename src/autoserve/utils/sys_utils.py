def cores():
    import os
    return os.cpu_count() or 1
