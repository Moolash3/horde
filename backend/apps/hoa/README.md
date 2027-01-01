# Hoa

Type: Background Service
Port: 4117

All jobs/workers are uniqued by [:worker, :queue, :args] and we use :infinity as the period.
:infinity can be used to indicate the job be considered a duplicate as long as jobs are retained.