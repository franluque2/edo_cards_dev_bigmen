--Hydradrive Deep Learning Model
Duel.LoadScript("big_skill_aux.lua")
local s, id = GetID()
function s.initial_effect(c)

        aux.GlobalCheck(s, function()
        s.used_this_skill_1 = {}
        s.used_this_skill_1[0] = false
        s.used_this_skill_1[1] = false

        aux.AddValuesReset(function()
			s.used_this_skill_1[0] = false
			s.used_this_skill_1[1] = false
		end)
    end)

    local e1, e2 = BSkillaux.CreateBasicSkill(c, id, s.flipconpassive, s.flipoppassive, nil, s.flipconactive, s.flipopactive, true, nil)
    c:RegisterEffect(e1)
    c:RegisterEffect(e2)
end

local CARD_JUDGMENT_ARROWS= 511009503
local CARD_PERFECTRON = 13203964


local hydradriveextracounts={}
hydradriveextracounts[0]={}
hydradriveextracounts[1]={}

function s.tributefilter(c)
    return c:IsType(TYPE_LINK) and c:IsReleasableByEffect()
end

function s.setfilter(c)
    return (c:IsType(TYPE_SPELL) and c:IsType(TYPE_LINK)) or (c:IsType(TYPE_TRAP) and c:IsType(TYPE_CONTINUOUS)) and c:IsSSetable()
end

function s.flipconactive(e, tp, eg, ep, ev, re, r, rp)
    local g = Duel.GetMatchingGroup(s.tributefilter, tp, LOCATION_MZONE, 0, nil)
    local gset = Duel.GetMatchingGroup(s.setfilter, tp, LOCATION_DECK, 0, nil)
    return #g > 0 and #gset > 0 and s.used_this_skill_1[tp] == false and aux.CanActivateSkill(tp)
end

function s.flipopactive(e, tp, eg, ep, ev, re, r, rp)
    s.used_this_skill_1[tp] = true

    Duel.Hint(HINT_CARD,tp,id)
    local g = Duel.GetMatchingGroup(s.tributefilter, tp, LOCATION_MZONE, 0, nil)
    local gset = Duel.GetMatchingGroup(s.setfilter, tp, LOCATION_DECK, 0, nil)

    local num=gset:GetClassCount(Card.GetCode)
    if num > Duel.GetLocationCount(tp, LOCATION_SZONE) then 
        num = Duel.GetLocationCount(tp, LOCATION_SZONE)
    end
    if num ==0 then return end

    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_RELEASE)
    local sg = g:Select(tp, 1, num, nil)
    Duel.Release(sg, REASON_EFFECT)

    Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_SET)
    local sgset = gset:Select(tp, #sg, #sg, nil)
    Duel.SSet(tp, sgset)
end

function s.flipconpassive(e, tp, eg, ep, ev, re, r, rp)
    return Duel.GetFlagEffect(tp, id) == 0 and Duel.GetCurrentChain() == 0
end

function s.flipoppassive(e, tp, eg, ep, ev, re, r, rp)
    Duel.RegisterFlagEffect(tp, id, 0, 0, 0)
    Duel.Hint(HINT_SKILL_FLIP, tp, id|(1 << 32))
    local c = e:GetHandler()

        s.registerhydradrives(tp)



        local e11=Effect.CreateEffect(e:GetHandler())
        e11:SetType(EFFECT_TYPE_FIELD)
        e11:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
        e11:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
        e11:SetTargetRange(0,1)
        e11:SetValue(s.damval)
        Duel.RegisterEffect(e11,tp)


            local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e2:SetCode(EVENT_MOVE)
    e2:SetCondition(function(_,_,eg) return eg:IsExists(Card.IsPreviousLocation,1,nil,LOCATION_EXTRA) end)
    e2:SetOperation(s.completehydradrives)
    Duel.RegisterEffect(e2,tp)


    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e1:SetCode(EVENT_ADJUST)
    e1:SetCondition(s.rewritecardscon)
    e1:SetOperation(s.rewritecardsop)
    Duel.RegisterEffect(e1,tp)

    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    e3:SetCode(EVENT_DESTROYED)
    e3:SetCondition(s.perfectronhydradrivecon)
    e3:SetOperation(s.perfectronhydradriveop)
    e3:SetCountLimit(1,id,EFFECT_COUNT_CODE_DUEL)
    Duel.RegisterEffect(e3,tp)


end

function s.linkedarrowfilter(c,tc)
    return c:IsFaceup() and c:IsCode(CARD_JUDGMENT_ARROWS) and c:GetLinkedGroup():IsContains(tc)
end

function s.isanarrowcontaining(c,tp)
    return Duel.IsExistingMatchingCard(s.linkedarrowfilter, tp, LOCATION_SZONE, 0, 1, nil,c)
end

function s.damval(e,rc)
	if not ((rc:GetLinkedGroup():FilterCount(Card.IsCode,nil,CARD_JUDGMENT_ARROWS)>0) or s.isanarrowcontaining(rc,e:GetHandlerPlayer())) then return -1 end
	return HALF_DAMAGE
end

function s.completefilter(c)
    return c:IsSetCard(0x577) and c:IsLink(1)
end


function s.registerhydradrives(tp)

    local g2=Duel.GetMatchingGroup(s.completefilter,tp,LOCATION_EXTRA,0,nil)
    for tc in g2:Iter() do
        local code=tc:GetCode()
        if not hydradriveextracounts[tp][code] then
            hydradriveextracounts[tp][code]=0
        end
        hydradriveextracounts[tp][code]=hydradriveextracounts[tp][code]+1
    end
end

function s.completehydradrives(e,tp,eg,ep,ev,re,r,rp)

    for code, count in pairs(hydradriveextracounts[tp]) do
        local num=Duel.GetMatchingGroupCount(Card.IsCode, tp, LOCATION_EXTRA, 0, nil, code)
        if count>num then
            for i=1, count-num do
                local token=Duel.CreateToken(tp, code)
                Duel.SendtoDeck(token, nil, SEQ_DECKBOTTOM, REASON_RULE)
            end
        end
    end
end


function s.rewritecardfilter(c)
    return c:IsOriginalSetCard(0x577) and c:IsType(TYPE_LINK) and c:GetFlagEffect(id)==0
end

function s.rewritecardscon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsExistingMatchingCard(s.rewritecardfilter, tp, LOCATION_ALL, 0, 1, nil)
end

function s.rewritecardsop(e,tp,eg,ep,ev,re,r,rp)
    local g = Duel.GetMatchingGroup(s.rewritecardfilter, tp, LOCATION_ALL, 0, nil)
    for tc in g:Iter() do
        tc:RegisterFlagEffect(id, 0, 0, 0)
        local effs={tc:GetOwnEffects()}
        for _, eff in ipairs(effs) do
            if eff:GetCode()==EFFECT_DISABLE then
                eff:Reset()

                tc:RegisterFlagEffect(id+500, 0, EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,0))

                local e3=Effect.CreateEffect(tc)
                e3:SetType(EFFECT_TYPE_SINGLE)
                e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
                e3:SetCode(EFFECT_IMMUNE_EFFECT)
                e3:SetRange(LOCATION_MZONE)
                e3:SetValue(s.immval)
                tc:RegisterEffect(e3)

            end
        end
    end
end

function s.immval(e,te)
	local trig_loc,trig_attr=Duel.GetChainInfo(0,CHAININFO_TRIGGERING_LOCATION,CHAININFO_TRIGGERING_ATTRIBUTE)
	if not (te:IsMonsterEffect() and te:IsActivated()) then return false end
	local c=e:GetHandler()
	local tc=te:GetHandler()
    if tc:GetControler()==c:GetControler() then return false end
	if not Duel.IsChainSolving() or (tc:IsRelateToEffect(te) and tc:IsFaceup() and tc:IsLocation(trig_loc)) then
		return c:IsAttribute(tc:GetAttribute())
	else
		return c:GetAttribute()&trig_attr>0
	end
end

function s.perfectronhydradrivecon(e,tp,eg,ep,ev,re,r,rp)
    return eg:IsExists(function(c)
        return c:IsType(TYPE_LINK) and c:IsLink(5) and c:GetPreviousControler()==tp and c:IsReason(REASON_DESTROY) and c:GetReasonPlayer()~=tp
    end, 1, nil)
end

function s.perfectronhydradriveop(e,tp,eg,ep,ev,re,r,rp)
    local token=Duel.CreateToken(tp, CARD_PERFECTRON)
    Duel.SendtoDeck(token, nil, SEQ_DECKBOTTOM, REASON_RULE)
end