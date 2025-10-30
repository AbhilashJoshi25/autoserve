from pydantic import BaseModel
class Workload(BaseModel):
    arrival_rate_rps: float
    prompt_len_mean: int
    completion_len_mean: int
