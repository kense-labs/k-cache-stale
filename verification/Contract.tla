---- MODULE Contract ----
\* sync: 1009f63d9093747ea7b5fc453115f04c41112922
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:4@1009f63
\* anchor accepted: verification/model.k:4@1009f63
\* anchor post: verification/model.k:4@1009f63
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {33,34,35,49,50,51,65,66,67,81,82,83,97,98,99}
Observed == {33,34,35,49,50,51,65,66,67,81,82,83,97,98,99}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:4@1009f63
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
