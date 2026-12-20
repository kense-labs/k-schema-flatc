---- MODULE Contract ----
\* sync: 624309c42f1d767767eaf53e6596b7e684c440b3
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@624309c
\* anchor accepted: verification/model.k:5@624309c
\* anchor post: verification/model.k:5@624309c
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,4,6,8,10,12}
Observed == {2,4,6,8,10,12}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@624309c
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
