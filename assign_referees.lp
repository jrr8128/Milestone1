% Code for ASU CSE 579 Knowledge  Representation Course Project
% Written/developed by Jason Roberts using project description documentation
% Input Descriptions
% Referee Fact 
% referee(rid, type, max_workload, prev_workload, prev_payment)
%    rid = ref ID (int), type = (i)nternal/(e)xternal
%    maxWL = int rng[0,720], max working minutes per day
%    prevWL = int, sum of all effort of all handled cases so far
%    prePymt = int, sum of prev pymts (0 if internal ref)

% Case Fact
% case(cid, type, effort, damage, postc, payment)
%   cid = case ID, type = domain of case,
%   effort = int, expected # working minutes to handle case
%   damage = int, amt of dmg in euros
%   postc = postal code, payment = int for external referee

% Maximum Damage
% externalMaxDamage(d)
%   d = int, cases w/ dmg > d must be handled by internal referees

% Preferences of Region
% prefRegion(rid, postc, pref)
%    rid = referee ID, postc = postal code, pref = int in range[0,3]

% Preference of Case Type
% prefType(rid, caset, pref)
%   ref id, caset = case type, pref = int in range[0,3] -> 0 = not allowed to take

% Output Description
% assign(cid, rid)
% case id, ref id

% Only want to see the assignments, not the facts/inputs.
#show assign/2.

% Choose 1 referee ID (RID) for each case ID (CID)
{ assign(CID, RID) : referee(RID,_,_,_,_) } = 1 :- case(CID,_,_,_,_,_).

% Defensive Programming (Probably not needed)
:- referee(RID, Type,_,_,_), Type != i, Type != e.

% Hard Constraints
% 1. max number of working minutes of referee must not exceeded by actual workload
total_effort(RID, Sum) :- referee(RID,_,_,_,_), Sum = #sum { Effort, CID : assign(CID, RID), case(CID,_,Effort,_,_,_)}.
:- total_effort(RID, Sum), referee(RID,_,Max_workload,_,_), Sum > Max_workload.

% 2. Case cannot be assigned to referee who is not in charge of the region of the case (pref = 0)
allowed_region_pref(RID, Postal_Code) :- prefRegion(RID, Postal_Code, Preference), Preference > 0.
:- assign(CID, RID), case(CID,_,_,_,Postal_Code,_), not allowed_region_pref(RID, Postal_Code).

% 3. Case cannot be assigned to referee who is not in charge of the type of case (pref = 0)
allowed_type_pref(RID, Case_Type) :- prefType(RID, Case_Type, Preference), Preference > 0.
:- assign(CID, RID), case(CID, Case_Type,_,_,_,_), not allowed_type_pref(RID, Case_Type).

% 4. Cases with amt of dmg > threshold can only be assigned to internal referees
:- assign(CID, RID), case(CID,_,_,Damage,_,_), referee(RID, Type,_,_,_), externalMaxDamage(Max_Damage), Damage > Max_Damage, Type = e.

% Weak Constraints
% 1. Use internal referees to minimize payments to external referees, constraint A is total external payments
external_pay(Pay, CID, RID) :- assign(CID,RID), case(CID,_,_,_,_,Payment), referee(RID,e,_,_,_), Pay = Payment.
:~ external_pay(Payment, CID, RID). [16*Payment@1, CID, RID]

% 2. Balance external referee payments with costs = |avg - overall payment|, constraint b = sum of these costs
new_payment_sum(Sum, RID) :-  referee(RID, e, _,_,_), Sum = #sum { Payment, CID: assign(CID,RID), case(CID,_,_,_,_,Payment)}.
overall_payment(Total_Sum, RID) :- referee(RID, e, _,_,Prev_Payment), new_payment_sum(New_Payment_Sum, RID),
    Total_Sum = New_Payment_Sum + Prev_Payment. 
total_all_payments(Sum) :- Sum = #sum { Total_Sum, RID : overall_payment(Total_Sum, RID)}.
external_ref_count(Count) :- Count = #count { RID: referee(RID,e,_,_,_)}.
average_payment(Average) :- total_all_payments(Sum), external_ref_count(Count), Average = Sum / Count.

divergence_pay_cost(Pay_Diff, RID) :- overall_payment(Total_Payment, RID), average_payment(Average), Pay_Diff = (Total_Payment - Average), Pay_Diff >= 0.
divergence_pay_cost(Pay_Diff, RID) :- overall_payment(Total_Payment, RID), average_payment(Average), Pay_Diff = (Average - Total_Payment), Pay_Diff > 0.
:~ divergence_pay_cost(Pay_Diff, RID). [7*Pay_Diff@1, pay, RID]

% 3. Balance workloads of all referees
total_workload(Sum, RID) :- referee(RID,_,_,Prev_Workload,_), total_effort(RID, Total_Effort), Sum = Total_Effort + Prev_Workload.
total_all_workloads(Sum) :- Sum = #sum{ Total_Workload, RID: total_workload(Total_Workload, RID)}.
ref_count(Count) :- Count = #count { RID: referee(RID,_,_,_,_)}.
average_workload(Average_Workload) :- total_all_workloads(Sum), ref_count(Count), Average_Workload = Sum / Count.

divergence_work_cost(Work_Diff, RID) :- total_workload(Total_Workload, RID), average_workload(Average), Work_Diff = (Total_Workload - Average), Work_Diff >= 0.
divergence_work_cost(Work_Diff, RID) :- total_workload(Total_Workload, RID), average_workload(Average), Work_Diff = (Average - Total_Workload), Work_Diff > 0.
:~ divergence_work_cost(Work_Diff, RID). [9*Work_Diff@1, work, RID]

% 4. Case type preferences weak constraint
pref_type_cost(Type_Diff, CID, RID) :- assign(CID,RID), case(CID, Case_Type,_,_,_,_), prefType(RID, Case_Type, Pref), Type_Diff = (3 - Pref).
:~ pref_type_cost(Type_Diff, CID, RID). [34*Type_Diff@1, type, CID, RID]

% 5. Case region preferences weak constraint
pref_region_cost(Region_Diff, CID, RID) :- assign(CID,RID), case(CID,_,_,_,POSTC,_), prefRegion(RID, POSTC, Pref), Region_Diff = (3 - Pref).
:~ pref_region_cost(Region_Diff, CID, RID). [34*Region_Diff@1, region, CID, RID]

