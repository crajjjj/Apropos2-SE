ScriptName Apropos2ActorAlias Extends ReferenceAlias

Import Apropos2Util
Import ApUtil
;Import SlaveTats

Actor Property ActorRef Auto
Actor Property PlayerRef  Auto
Apropos2SystemConfig Property Config Auto
Apropos2Framework Property Framework Auto
Apropos2DescriptionDb Property Database Auto
Apropos2Descriptions Property Descriptions Auto
SexLabFramework Property SexLab Auto
slaUtilScr Property SlaUtil Auto
bool cleanSpellsWhenWTDisabled = true
Int _lastVaginalSexPass = 0
Int _lastAnalSexPass = 0
Int _lastOralSexPass = 0

; raw w&t values.
Int _vaginalWearTear = 0
Int _analWearTear = 0
Int _oralWearTear = 0

; 0 - 9 state variables - indices into W&T effect labels.
Int _vaginalState = 0
Int _analState = 0
Int _oralState = 0

; raw w&t general abuse values
Int _abuseVaginalWearTear = 0
Int _abuseAnalWearTear = 0
Int _abuseOralWearTear = 0

; 0 - 9 state variables - indices into W&T Textures
Int _abuseVaginalState = 0
Int _abuseAnalState = 0
Int _abuseOralState = 0

; raw w&t Creature abuse values
Int _creatureAbuseVaginalWearTear = 0
Int _creatureAbuseAnalWearTear = 0
Int _creatureAbuseOralWearTear = 0

; 0 - 9 state variables - indices into W&T Textures
Int _creatureAbuseVaginalState = 0
Int _creatureAbuseAnalState = 0
Int _creatureAbuseOralState = 0

; raw w&t Daedric abuse values
Int _daedricAbuseVaginalWearTear = 0
Int _daedricAbuseAnalWearTear = 0
Int _daedricAbuseOralWearTear = 0

; 0 - 9 state variables - indices into W&T Textures
Int _daedricAbuseVaginalState = 0
Int _daedricAbuseAnalState = 0
Int _daedricAbuseOralState = 0

String _deferredWTChange = ""
String _deferredWTChangeEffectiveVoice = ""
String _deferredWTChangeBodyPart = ""

Int _lastAfterEffectsBodyTxrMapId
Int _lastAfterEffectsFaceTxrMapId
Int _lastCutsScratchesTxrMapId
Int _lastDaedricScarsTxrMapId
Int _lastTearsSobsTxrMapId
Int _lastMascaraSmearTxrMapId1
Int _lastMascaraSmearTxrMapId2

; Lacrima (procedural tears) in place of the tears and mascara textures: whether this
; alias made the actor cry, and whether an abusive scene raised the abuse W&T since the
; last texture update (a consensual scene re-applies the textures too, and must not
; start a cry)
Bool _lacrimaCrying = False
Bool _lacrimaAbusePending = False

Int _currentHour = 0
Float _lastGameTime = 0.0

Int _aproposId = -1

Int _lastActiveActorArousal = 0 

Int Property Id 
    Int Function get()
        Return _aproposId
    EndFunction
    Function set(Int new_value)
        _aproposId = new_value
    EndFunction
EndProperty

String Property VaginalWearTear
    String Function get()
        Return Database.GetRandomWearAndTearDescriptor(_vaginalState)
    EndFunction
EndProperty

String Property AnalWearTear
    String Function get()
        Return Database.GetRandomWearAndTearDescriptor(_analState)
    EndFunction
EndProperty

String Property OralWearTear
    String Function get()
        Return Database.GetRandomWearAndTearDescriptor(_oralState)
    EndFunction
EndProperty

Int Property AverageAbuseState
    Int Function get()
        Return Average3(_abuseVaginalState, _abuseAnalState, _abuseOralState)
    EndFunction
EndProperty

Int Property AverageCreatureAbuseState
    Int Function get()
        Return Average2(_creatureAbuseVaginalState, _creatureAbuseAnalState)
    EndFunction
EndProperty

Int Property AverageDaedricAbuseState
    Int Function get()
        Return Average2(_daedricAbuseVaginalState, _daedricAbuseAnalState)
    EndFunction
EndProperty

Int Property VaginalWearTearState
    Int Function get()
        Return _vaginalState
    EndFunction
EndProperty

Function OverrideVaginalWearTearState(Int newValue, Bool updateAbuse, Bool updateCreatureAbuse, Bool updateDaedricAbuse)
    If Config.DebugMessagesEnabled
        Log("Overriding VaginalWearTearState to " + newValue)
    EndIf
    Int oldState = _vaginalState
    _vaginalState = newValue
    SendWearTearStateChanged(GetActor(), "Vaginal", oldState, newValue)
    ; make sure we update the wear tear amount inferred from state.
    Int wearTearAmount = MapWearTearStateToAmount(newValue)
    _vaginalWearTear = wearTearAmount

    If updateAbuse 
        _abuseVaginalState = newValue
        _abuseVaginalWearTear = wearTearAmount
    EndIf

    If updateCreatureAbuse
        _creatureAbuseVaginalState = newValue
        _creatureAbuseVaginalWearTear = wearTearAmount
    EndIf

    If updateDaedricAbuse
        _daedricAbuseVaginalState = newValue
        _daedricAbuseVaginalWearTear = wearTearAmount
    EndIf

EndFunction

Int Property AnalWearTearState
    Int Function get()
        Return _analState
    EndFunction
EndProperty

Function OverrideAnalWearTearState(Int newValue, Bool updateAbuse, Bool updateCreatureAbuse, Bool updateDaedricAbuse) 
    If Config.DebugMessagesEnabled 
        Log("Overriding AnalWearTearState to " + newValue)
    EndIf
    Int oldState = _analState
    _analState = newValue
    SendWearTearStateChanged(GetActor(), "Anal", oldState, newValue)
    ; make sure we update the wear tear amount inferred from state.
    Int inferredAmount = MapWearTearStateToAmount(newValue)      
    _analWearTear = inferredAmount

    If updateAbuse 
        _abuseAnalState = newValue
        _abuseAnalWearTear = inferredAmount
    EndIf

    If updateCreatureAbuse
        _creatureAbuseAnalState = newValue
        _creatureAbuseAnalWearTear = inferredAmount
    EndIf

    If updateDaedricAbuse
        _daedricAbuseAnalState = newValue
        _daedricAbuseAnalWearTear = inferredAmount
    EndIf
         
EndFunction

Int Property OralWearTearState
    Int Function get()
        Return _oralState
    EndFunction
EndProperty

Function OverrideOralWearTearState(Int newValue, Bool updateAbuse, Bool updateCreatureAbuse, Bool updateDaedricAbuse) 
    If Config.DebugMessagesEnabled
        Log("Overriding OralWearTearState to " + newValue)
    EndIf
    Int oldState = _oralState
    _oralState = newValue
    SendWearTearStateChanged(GetActor(), "Oral", oldState, newValue)
    ; make sure we update the wear tear amount inferred from state.
    Int inferredAmount = MapWearTearStateToAmount(newValue)   
    _oralWearTear = inferredAmount     

    If updateAbuse 
        _abuseOralState = newValue
        _abuseOralWearTear = inferredAmount
    EndIf

    If updateCreatureAbuse
        ; Leaving these two commented out for now - oral creature and daedric is
        ; in limbo right now since we don't ever actually increase these values.        
        _creatureAbuseOralState = newValue
        ;_creatureAbuseOralWearTear = inferredAmount
    EndIf

    If updateDaedricAbuse
        ; Leaving these two commented out for now - oral creature and daedric is
        ; in limbo right now since we don't ever actually increase these values.
        _daedricAbuseOralState = newValue
        ;_daedricAbuseOralWearTear = inferredAmount
    EndIf    
EndFunction

Actor Function GetActor()
    Return ActorRef
EndFunction

Event OnInit() 
    ;GotoState("ReadyForTracking")
EndEvent

Event OnObjectEquipped(Form akBaseObject, ObjectReference akReference)
    ApplyConsumable(akBaseObject)
EndEvent

Auto State ReadyForTracking
    Event OnBeginState()
        If Config.TraceMessagesEnabled
            Log("ReadyForTracking.OnBeginState")
        EndIf
        ActorRef = none
        _currentHour = 0
        _lastGameTime = 0.0        
        Clear()
    EndEvent
    
    Event OnUpdate()
        ; catch any pending updates
    EndEvent

    Function Track(Actor anActor, Int actorSlot)
        If config.TraceMessagesEnabled
            LogActor(anActor, "Track(), slot=" + actorSlot)
        EndIf
        ForceRefTo(anActor)
        ActorRef = GetActorRef()
        Id = actorSlot
        GoToState("Tracking")
    EndFunction        
EndState

State Tracking
    Event OnBeginState()
        If Config.TraceMessagesEnabled
            Log("Tracking.OnBeginState")
        EndIf
        _lastGameTime = Utility.GetCurrentGameTime()
        RegisterForSingleUpdateGameTime(Config.FrequencyWearTearDegrade)
    EndEvent

    Event OnUpdate()
        If Config.TraceMessagesEnabled
            Log("Tracking.OnUpdate()")
            Log("_deferredWTChange: " + _deferredWTChange + ", _deferredWTChangeEffectiveVoice: " + _deferredWTChangeEffectiveVoice + ", _deferredWTChangeBodyPart: " + _deferredWTChangeBodyPart)
        EndIf
        If _deferredWTChange != "" ; was there a deferred WT change message?
            DisplayWearTearChangedMessage(_deferredWTChange, _deferredWTChangeEffectiveVoice, _deferredWTChangeBodyPart, True)
        EndIf
    EndEvent

    Event OnUpdateGameTime()
        UnregisterForUpdateGameTime()

        ; The player stays tracked once healed. With nothing left to heal a degrade pass
        ; would only rebuild the body and resync the tattoos every period for nothing.
        If GetActor() == PlayerRef && !HasWearTearLeft()
            _lastGameTime = Utility.GetCurrentGameTime()
            RegisterForSingleUpdateGameTime(Config.FrequencyWearTearDegrade)
            Return
        EndIf

        If _lastGameTime == 0.0
            _lastGameTime  = Utility.GetCurrentGameTime()
        EndIf       

        Float currentTime = Utility.GetCurrentGameTime()
        Float hoursPassedFloat = (currentTime - _lastGameTime) * 24
        Int hoursPassed = hoursPassedFloat As Int

        If hoursPassed <= 0
            hoursPassed = 1
        EndIf

        Int timePeriodsPassed = hoursPassed / Config.FrequencyWearTearDegrade

        Log("hoursPassed=" + hoursPassed + ", periods=" + timePeriodsPassed)

        Int periodCount = 0
        Float chanceDegrade = Config.ChanceWTDegrade

        While periodCount < timePeriodsPassed
            If Utility.RandomInt() <= chanceDegrade 
                DegradeWearAndTear()
            EndIf
            periodCount += 1
            Log("... computed period: " + periodCount)
        EndWhile

        _lastGameTime = currentTime
        ApplyEffectsAndTextures(increasingAbuse=False)

        RegisterForSingleUpdateGameTime(Config.FrequencyWearTearDegrade)
    EndEvent

    Function ProcessStageStart(Actor[] all_actors)
        If all_actors.Length <= 1
            Return
        EndIf

        Int i = 0
        Int tot = 0
        While i < all_actors.Length 
            Actor test = all_actors[i]
            If test != GetActor()
                tot += SlaUtil.GetActorArousal(all_actors[i])
            EndIf
            i += 1
        EndWhile
        ;Console("tot: " + tot)
        _lastActiveActorArousal = tot / (all_actors.Length - 1)
        ;Console("LastArousal: " + _lastActiveActorArousal)
    EndFunction

    Function ProcessOrgasm(SslThreadController thread, Actor activeActor, Bool hasVictimOrAggressive, String damageClass, String[] bodyPartsAffected)
        SslBaseAnimation animation = thread.Animation
        String primaryName = GetActor().GetDisplayName()
        String activeName = activeActor.GetDisplayName()
        If Config.TraceMessagesEnabled 
            Log("ProcessOrgasm:" + primaryName + "," + activeName + "," + StringIfElse(hasVictimOrAggressive, "VictimOrAggro") + "," + damageClass + "," + bodyPartsAffected)
        EndIf

        String effectiveVoice = Config.GetEffectiveNarrativeVoice(GetActor() == PlayerRef)

        String partner
        If thread.HasCreature
            partner = GetCreatureFromAnimation(animation, activeActor)
        Else
            partner = "Male"
        EndIf

        Utility.Wait(1)
        ;Descriptions.DisplayArbitraryTokenizedString(tokenizedString, true, activeActor, GetActor())         
        Descriptions.DisplayFemaleActorHugeOrLargeLoadDescriptions(thread, partner, hasVictimOrAggressive, activeActor, GetActor(), effectiveVoice, bodyPartsAffected[0], _lastActiveActorArousal)

    EndFunction

    Function DoDisplayWearTearChangedMessage(Actor anActor, String change, String effectiveVoice, String bodyPart)
        If Config.DebugMessagesEnabled
            LogActor(anActor, "DisplayWearTearChangedMessage: actor is not in combat or searching or animating.")
            Log("... Displaying WT changed message...")
        EndIf

        sslBaseVoice voice = SexLab.PickVoice(anActor)
        Int level = Min(AverageAbuseState * 10, 30)
        If change == "Increased"
			if(Config.WTStagger)
				Config.WTStaggerSpell.cast(anActor)
			endif
            voice.Moan(anActor, level, True)
        Else
            Int arousal = Framework.GetActorArousal(anActor)
            If Config.AutoMasturbateEnabled && (arousal >= Config.MinArousalAutoMasturbate) && Framework.IsValidForAutoMasturbate(anActor)

                String msg = ""
                If effectiveVoice == "1st Person"
                    msg = "There's an itch ... and I'm so horny..."
                ElseIf effectiveVoice == "2nd Person"
                    msg = "There's an itch ... and you're so horny..."
                Else
                    msg = "There's an itch ... and she's so horny..."
                EndIf

                If (PlayerRef == anActor)
                    Game.DisablePlayerControls()
                EndIf
                Framework.Masturbate(anActor)
                Descriptions.PresentMessage(msg, None)
                If (PlayerRef == anActor)
                    Game.EnablePlayerControls()
                EndIf
            Else
                voice.Moan(anActor, level, False)                    
            EndIf
        EndIf
        Descriptions.DisplayFemaleActorWearTearChangedMessage(change, anActor, effectiveVoice, bodyPart)    
    EndFunction

    Function DisplayWearTearChangedMessage(String change, String effectiveVoice, String bodyPart, Bool scheduled = False)
        If Config.TraceMessagesEnabled
            Log("DisplayWearTearChangedMessage(change=" + change + ", effectiveVoice=" + effectiveVoice + ", bodyPart=" + bodyPart +")")
        EndIf
        Actor anActor = GetActor()

        If !Framework.IsValidActor(anActor)
            Return ; do nothing if not a valid (e.g. dead) actor
        EndIf
        
        If !Framework.IsActorQuiesced(anActor)
            Int randomWait

            If scheduled
                ; re-schedule
                randomWait = Utility.RandomInt(1, 5) * 60; wait 1 - 5 minutes                
                If Config.DebugMessagesEnabled
                    LogActor(anActor, "DisplayWearTearChangedMessage: actor is in combat or searching or animating. Waiting " + randomWait + "sec.")
                EndIf
                RegisterForSingleUpdate(randomWait)
            ElseIf _deferredWTChange == "" && _deferredWTChangeEffectiveVoice == "" && _deferredWTChangeBodyPart == ""
                ; Only schedule a random update to display the message if we aren't already scheduled!
                _deferredWTChange = change
                _deferredWTChangeEffectiveVoice = effectiveVoice
                _deferredWTChangeBodyPart = bodyPart

                randomWait = Utility.RandomInt(1, 5) * 60; wait 1 - 5 minutes 
                If Config.DebugMessagesEnabled
                    LogActor(anActor, "DisplayWearTearChangedMessage: actor is in combat or searching or animating. Waiting " + randomWait + "sec.")
                EndIf
                RegisterForSingleUpdate(randomWait)
            EndIf

        Else
            DoDisplayWearTearChangedMessage(anActor, change, effectiveVoice, bodyPart)
            
            _deferredWTChange = ""
            _deferredWTChangeEffectiveVoice = ""
            _deferredWTChangeBodyPart = ""               
        EndIf
    EndFunction
    
    Function UpdateWearTearEffects()

        Actor anActor = GetActor()

        If !Config.WTEffectsEnabled
            if cleanSpellsWhenWTDisabled
                 DispellAllSpells(anActor)
                 cleanSpellsWhenWTDisabled = false
            endif
            Return
        EndIf
        cleanSpellsWhenWTDisabled = true
        If Config.TraceMessagesEnabled
            DebugActor(anActor, "UpdateWearTearEffects for actor")
        EndIf

        Int oralMagickaRegenDebuff
        Int oralSpeechDebuff

        Int vaginalSHRegenDebuff
        Int vaginalMovementDebuff

        Int analSHRegenDebuff
        Int analMovementDebuff

        Bool castOralDebuff = False
        Bool castVaginalDebuff = False
        Bool castAnalDebuff = False

        String level

        DispellAllSpells(anActor)

        If _oralState >= 4

            castOralDebuff = True

            String oral = "oral"

            If config.HardcoreWTEffectsEnabled
                oral += "-hc"
            EndIf             
               
            String keyBase = QueryKey("wearteareffects", oral, "level" + _oralState)

            String oralMagickaRegenDebuffKey = keyBase + ".magickaregen"
            If Config.TraceMessagesEnabled
                Log("oralMagickaRegenDebuffKey = " + oralMagickaRegenDebuffKey)
            EndIf
            oralMagickaRegenDebuff = JDB.solveInt(oralMagickaRegenDebuffKey)

            String oralSpeechDebuffKey = keyBase + ".speech"
            If Config.TraceMessagesEnabled
                Log("oralSpeechDebuffKey = " + oralSpeechDebuffKey)
            EndIf            
            oralSpeechDebuff = JDB.solveInt(oralSpeechDebuffKey)                
        EndIf

        If _vaginalState >= 4

            castVaginalDebuff = True

            String vaginal = "vaginal"

            If config.HardcoreWTEffectsEnabled
                vaginal += "-hc"
            EndIf             
               
            String keyBase = QueryKey("wearteareffects", vaginal, "level" + _vaginalState)

            String vaginalSHRegenDebuffKey = keyBase + ".shregen"
            If Config.TraceMessagesEnabled
                Log("vaginalSHRegenDebuffKey = " + vaginalSHRegenDebuffKey)
            EndIf
            vaginalSHRegenDebuff = JDB.solveInt(vaginalSHRegenDebuffKey)

            String vaginalMovementDebuffKey = keyBase + ".movement"
            If Config.TraceMessagesEnabled
                Log("vaginalMovementDebuffKey = " + vaginalMovementDebuffKey)
            EndIf            
            vaginalMovementDebuff = JDB.solveInt(vaginalMovementDebuffKey)                
        EndIf    

        If _analState >= 4

            castAnalDebuff = True

            String anal = "anal"

            If config.HardcoreWTEffectsEnabled
                anal += "-hc"
            EndIf             
               
            String keyBase = QueryKey("wearteareffects", anal, "level" + _analState)

            String analSHRegenDebuffKey = keyBase + ".shregen"
            If Config.TraceMessagesEnabled
                Log("analSHRegenDebuffKey = " + analSHRegenDebuffKey)
            EndIf
            analSHRegenDebuff = JDB.solveInt(analSHRegenDebuffKey)

            String analMovementDebuffKey = keyBase + ".movement"
            If Config.TraceMessagesEnabled
                Log("analMovementDebuffKey = " + analMovementDebuffKey)
            EndIf            
            analMovementDebuff = JDB.solveInt(analMovementDebuffKey)                
        EndIf

        If castOralDebuff
            If oralMagickaRegenDebuff > 0
                Config.OralMagickaDebuffSpell.SetNthEffectMagnitude(0, oralMagickaRegenDebuff)
                anActor.AddSpell(Config.OralMagickaDebuffSpell, False)
                Debug("Added oral WT Magicka Debuff spell to actor with magnitude=" + oralMagickaRegenDebuff)
            EndIf

            If oralSpeechDebuff > 0
                Config.OralSpeechDebuffSpell.SetNthEffectMagnitude(0, oralSpeechDebuff)
                anActor.AddSpell(Config.OralSpeechDebuffSpell, False)
                Debug("Added oral WT Speech Debuff spell to actor with magnitude=" + oralSpeechDebuff)
            EndIf
        EndIf

        If castVaginalDebuff
            If vaginalSHRegenDebuff > 0
                Config.VaginalHealthDebuffSpell.SetNthEffectMagnitude(0, vaginalSHRegenDebuff)
                Config.VaginalStaminaDebuffSpell.SetNthEffectMagnitude(0, vaginalSHRegenDebuff)
                anActor.AddSpell(Config.VaginalHealthDebuffSpell, False)
                anActor.AddSpell(Config.VaginalStaminaDebuffSpell, False)
                Debug("Added vaginal WT S&H Debuff spell to actor with magnitude=" + vaginalSHRegenDebuff)
            EndIf

            If vaginalMovementDebuff > 0
                Config.VaginalSpeedDebuffSpell.SetNthEffectMagnitude(0, vaginalMovementDebuff)
                anActor.AddSpell(Config.VaginalSpeedDebuffSpell, False)
                Debug("Added vaginal WT Speed Debuff spell to actor with magnitude=" + vaginalMovementDebuff)
            EndIf
        EndIf

        If castAnalDebuff
            If analSHRegenDebuff > 0
                Config.AnalHealthDebuffSpell.SetNthEffectMagnitude(0, analSHRegenDebuff)
                Config.AnalStaminaDebuffSpell.SetNthEffectMagnitude(0, analSHRegenDebuff)
                anActor.AddSpell(Config.AnalHealthDebuffSpell, False)
                anActor.AddSpell(Config.AnalStaminaDebuffSpell, False)
                Debug("Added anal WT S&H Debuff spell to actor with magnitude=" + analSHRegenDebuff)
            EndIf
            
            If analMovementDebuff > 0
                Config.AnalSpeedDebuffSpell.SetNthEffectMagnitude(0, analMovementDebuff)
                anActor.AddSpell(Config.AnalSpeedDebuffSpell, False)
                Debug("Added anal WT Speed Debuff spell to actor with magnitude=" + analMovementDebuff)
            EndIf   
        EndIf

    EndFunction      

    Function UpdateAbuseTextures(bool increasingAbuse)
        ; Int Function AddTattoo(Actor anActor, String name, String texture, String section, String area, Int slot, Int colorTint)

        Actor anActor = GetActor()
        ; remove previous textures FIRST - even if skin textures were just disabled in the MCM,
        ; so existing abuse textures get cleaned up instead of being left stuck on the actor.
        RemoveAllAbuseTextures(anActor)

        ; Lacrima, when installed and chosen, sheds real tears for the tears and mascara
        ; levels; the Slavetats textures for them are then skipped. A cry starts only after
        ; a scene that raised the abuse W&T, never on a degrade, a heal or a load.
        Bool abused = _lacrimaAbusePending
        _lacrimaAbusePending = False
        Bool tearsByLacrima = Config.UseLacrima()
        Bool tatsPresent = Config.CheckSystemComponent("Slavetats")

        If !Config.EnableSkinTextures
            StopLacrimaTears(anActor)
            If tatsPresent
                Slavetats.synchronize_tattoos(anActor, True)
            EndIf
            Return
        EndIf

        If tearsByLacrima && increasingAbuse && abused
            CryWithLacrima(anActor, AverageAbuseState)
        EndIf

        If !tatsPresent
            Return
        EndIf

        If Config.EnableAfterEffects || Config.EnableTearsAndSobs || Config.EnableMascaraSmears ; general abuse
            Int slot = -1; 1

            If Config.EnableTearsAndSobs
                Int metric = AverageAbuseState
                If metric == 9
                    _lastAfterEffectsFaceTxrMapId = AddTattoo(anActor, "battered", "After Effects\\face_battered.dds", "After Effects", "Face", slot)
                ElseIf tearsByLacrima
                    ; the tears came from Lacrima above
                ElseIf metric == 8 && increasingAbuse
                    _lastTearsSobsTxrMapId = AddTattoo(anActor, "Sob 2", "Sob Tears\\sob_2.dds", "Tears", "Face", slot)
                ElseIf metric == 7 && increasingAbuse
                    _lastTearsSobsTxrMapId = AddTattoo(anActor, "Sob 1", "Sob Tears\\sob_1.dds", "Tears", "Face", slot)
                ElseIf metric == 6 && increasingAbuse
                    _lastTearsSobsTxrMapId = AddTattoo(anActor, "Tears 3", "Sob Tears\\tears_3.dds", "Tears", "Face", slot)
                ElseIf metric == 5 && increasingAbuse
                    _lastTearsSobsTxrMapId = AddTattoo(anActor, "Tears 2", "Sob Tears\\tears_2.dds", "Tears", "Face", slot)
                ElseIf metric == 4 && increasingAbuse
                    _lastTearsSobsTxrMapId = AddTattoo(anActor, "Tears 1", "Sob Tears\\tears_1.dds", "Tears", "Face", slot)
                EndIf
            EndIf

            If Config.EnableMascaraSmears && increasingAbuse && !tearsByLacrima
                Int metric = AverageAbuseState
                If metric <= 3 && metric > 0
                    _lastMascaraSmearTxrMapId1 = AddTattoo(anActor, "Running Mascara (left)", "makeup\\left_cheek_tears.dds", "Makeup", "Face", slot, colorTint=Config.MascaraTatsColorTint)
                    _lastMascaraSmearTxrMapId2 = AddTattoo(anActor, "Running Mascara (right)", "makeup\\right_cheek_tears.dds", "Makeup", "Face", slot, colorTint=Config.MascaraTatsColorTint)
                EndIf
            EndIf

            If Config.EnableAfterEffects
                Int metric = Max4(AverageAbuseState, _abuseAnalState, _abuseOralState, _abuseVaginalState)
                If metric == 9
                    _lastAfterEffectsBodyTxrMapId = AddTattoo(anActor, "After Effects 4", "After Effects\\after_effects_4.dds", "After Effects", "Body", slot)
                ElseIf metric >= 7
                    _lastAfterEffectsBodyTxrMapId = AddTattoo(anActor, "After Effects 3", "After Effects\\after_effects_3.dds", "After Effects", "Body", slot)
                ElseIf metric >= 6
                    _lastAfterEffectsBodyTxrMapId = AddTattoo(anActor, "After Effects 2", "After Effects\\after_effects_2.dds", "After Effects", "Body", slot)
                ElseIf metric >= 5
                    _lastAfterEffectsBodyTxrMapId = AddTattoo(anActor, "After Effects 1", "After Effects\\after_effects_1.dds", "After Effects", "Body", slot)
                EndIf
            EndIf

        EndIf

        If Config.EnableCutScratches ; creature abuse
            Int metric = Max4(AverageCreatureAbuseState, _creatureAbuseAnalState, _creatureAbuseOralState, _creatureAbuseVaginalState)
            Int slot = -1; 2
            If metric == 9
                _lastCutsScratchesTxrMapId = AddTattoo(anActor, "Cuts 3", "After Effects\\cuts_3.dds", "Cuts", "Body", slot)
            ElseIf metric >= 7
                _lastCutsScratchesTxrMapId = AddTattoo(anActor, "Cuts 2", "After Effects\\cuts_2.dds", "Cuts", "Body", slot)
            ElseIf metric >= 5
                _lastCutsScratchesTxrMapId = AddTattoo(anActor, "Cuts 1", "After Effects\\cuts_1.dds", "Cuts", "Body", slot) 
            EndIf
        EndIf

        If Config.EnableDaedricScars
            Int metric = Max4(AverageDaedricAbuseState, _daedricAbuseAnalState, _daedricAbuseOralState, _daedricAbuseVaginalState)
            Int slot = -1; 3
            If metric == 9
                _lastDaedricScarsTxrMapId = AddTattoo(anActor, "Scars 3", "Scars Dirt\\scarred_3.dds", "Scars", "Body", slot)
            ElseIf metric >= 7
                _lastDaedricScarsTxrMapId = AddTattoo(anActor, "Scars 2", "Scars Dirt\\scarred_2.dds", "Scars", "Body", slot)
            ElseIf metric >= 5
                _lastDaedricScarsTxrMapId = AddTattoo(anActor, "Scars 1", "Scars Dirt\\scarred_1.dds", "Scars", "Body", slot)
            EndIf
        EndIf

        If Slavetats.synchronize_tattoos(anActor, True)
            If Config.DebugMessagesEnabled
                Debug("Failed to synchronize_tattoos")
            EndIf
        EndIf

    EndFunction

    Function RemoveAllAbuseTextures(Actor anActor, Bool synchronize = False)
        RemoveAfterEffectsTextures(anActor)
        RemoveTearsSobsTextures(anActor)
        RemoveMascaraSmearTextures(anActor)
        RemoveCutsScratchesTextures(anActor)
        RemoveDaedricScarsTextures(anActor)
        If synchronize && Slavetats.synchronize_tattoos(anActor, True)
            Debug("Failed to synchronize_tattoos")
        EndIf
    EndFunction

    Function RemoveAfterEffectsTextures(Actor anActor)
        Debug("AproposActorAlias.RemoveAfterEffectsTexture")
        If _lastAfterEffectsBodyTxrMapId != 0
            If Slavetats.remove_tattoos(anActor, _lastAfterEffectsBodyTxrMapId)
                Debug("Failed to remove tattoo - AfterEffectsBody")
            Else
                JValue.release(_lastAfterEffectsBodyTxrMapId)
                _lastAfterEffectsBodyTxrMapId = 0
            EndIf
        EndIf
    EndFunction

    Function RemoveMascaraSmearTextures(Actor anActor)
        Debug("AproposActorAlias.RemoveMascaraSmearTextures")
        If _lastMascaraSmearTxrMapId1 != 0
            If Slavetats.remove_tattoos(anActor, _lastMascaraSmearTxrMapId1)
                Debug("Failed to remove tattoo - Mascara Tears")
            Else
                JValue.release(_lastMascaraSmearTxrMapId1)
                _lastMascaraSmearTxrMapId1 = 0
            EndIf
        EndIf
        If _lastMascaraSmearTxrMapId2 != 0
            If Slavetats.remove_tattoos(anActor, _lastMascaraSmearTxrMapId2)
                Debug("Failed to remove tattoo - Mascara Tears")
            Else
                JValue.release(_lastMascaraSmearTxrMapId2)
                _lastMascaraSmearTxrMapId2 = 0
            EndIf
        EndIf 
    EndFunction

    Function RemoveTearsSobsTextures(Actor anActor)
        Debug("AproposActorAlias.RemoveTearsSobsTexture")
        If _lastTearsSobsTxrMapId != 0
            If Slavetats.remove_tattoos(anActor, _lastTearsSobsTxrMapId)
                Debug("Failed to remove tattoo - TearsSobs")
            Else
                JValue.release(_lastTearsSobsTxrMapId)
                _lastTearsSobsTxrMapId = 0
            EndIf
        EndIf
        If _lastAfterEffectsFaceTxrMapId != 0
            If Slavetats.remove_tattoos(anActor, _lastAfterEffectsFaceTxrMapId)
                Debug("Failed to remove tattoo - AfterEffectsFace")
            Else
                JValue.release(_lastAfterEffectsFaceTxrMapId)
                _lastAfterEffectsFaceTxrMapId = 0
            EndIf
        EndIf    
    EndFunction

    Function RemoveCutsScratchesTextures(Actor anActor)
        Debug("AproposActorAlias.RemoveCutsScratchesTexture")
        If _lastCutsScratchesTxrMapId != 0
            If Slavetats.remove_tattoos(anActor, _lastCutsScratchesTxrMapId)
                Debug("Failed to remove tattoo - CutsScratches")
            Else
                JValue.release(_lastCutsScratchesTxrMapId)
                _lastCutsScratchesTxrMapId = 0
            EndIf
        EndIf 
    EndFunction

    Function RemoveDaedricScarsTextures(Actor anActor)
        Debug("AproposActorAlias.RemoveDaedricScarsTexture")
        If _lastDaedricScarsTxrMapId != 0
            If Slavetats.remove_tattoos(anActor, _lastDaedricScarsTxrMapId)
                Debug("Failed to remove tattoo - DaedricScars")
            Else
                JValue.release(_lastDaedricScarsTxrMapId)
                _lastDaedricScarsTxrMapId = 0
            EndIf
        EndIf    
    EndFunction         

    Function DispellAllSpells(Actor anActor)
        If Config.DebugMessagesEnabled
            Log("Removing debuff spells from " + anACtor.GetLeveledActorBase().GetName())
        EndIf

        If anActor.HasSpell(Config.OralMagickaDebuffSpell)
            anActor.RemoveSpell(Config.OralMagickaDebuffSpell)
        EndIf
        If anActor.HasSpell(Config.OralSpeechDebuffSpell)
            anActor.RemoveSpell(Config.OralSpeechDebuffSpell)
        EndIf
        If anActor.HasSpell(Config.AnalHealthDebuffSpell)
            anActor.RemoveSpell(Config.AnalHealthDebuffSpell)
        EndIf
        If anActor.HasSpell(Config.AnalStaminaDebuffSpell)
            anActor.RemoveSpell(Config.AnalStaminaDebuffSpell)
        EndIf    
        If anActor.HasSpell(Config.AnalSpeedDebuffSpell)
            anActor.RemoveSpell(Config.AnalSpeedDebuffSpell)
        EndIf
        If anActor.HasSpell(Config.VaginalHealthDebuffSpell)
            anActor.RemoveSpell(Config.VaginalHealthDebuffSpell)
        EndIf
        If anActor.HasSpell(Config.VaginalStaminaDebuffSpell)
            anActor.RemoveSpell(Config.VaginalStaminaDebuffSpell)
        EndIf    
        If anActor.HasSpell(Config.VaginalSpeedDebuffSpell)
            anActor.RemoveSpell(Config.VaginalSpeedDebuffSpell)
        EndIf                    
    EndFunction

    Function ApplyEffectsAndTextures(bool increasingAbuse)
        UpdateWearTearEffects()
        UpdateAbuseTextures(increasingAbuse=increasingAbuse)
		SetWTMorphs()
    EndFunction 
         
    Function DegradeWearAndTear()
        String name = GetActor().GetLeveledActorBase().GetName()

        If Config.DebugMessagesEnabled
            Log("Reducing " + name + "'s sexual wear and tear...")

            Log("DegradeWearAndTear")
            Log(name + ": Last Vaginal Sex Pass : " + _lastVaginalSexPass)
            Log(name + ": Last Anal Sex Pass : " + _lastAnalSexPass)
            Log(name + ": Last Oral Sex Pass : " + _lastOralSexPass)            
        EndIf

        Float degradeFactor = config.WTDegradeFactor
        
        Int vaginalWTReduction =  (Math.pow(_lastVaginalSexPass, degradeFactor) * 15.0) As Int
        Int analWTReduction =  (Math.pow(_lastAnalSexPass, degradeFactor) * 15.0) As Int
        Int oralWTReduction =  (Math.pow(_lastOralSexPass, degradeFactor) * 15.0) As Int
        
        If config.DebugMessagesEnabled
            Log("WTDegradeFactor : " + degradeFactor)
            Log(name + ": Vaginal WT reduction amount : " + vaginalWTReduction)
            Log(name + ": Anal WT reduction amount : " + analWTReduction)
            Log(name + ": Oral WT reduction amount : " + oralWTReduction)
        EndIf 
        
        ApplyReducedVaginalWearAndTearAmount(vaginalWTReduction)
        ApplyReducedAnalWearAndTearAmount(analWTReduction)
        ApplyReducedOralWearAndTearAmount(oralWTReduction)

        ApplyReducedVaginalAbuseWearAndTearAmount(vaginalWTReduction)
        ApplyReducedAnalAbuseWearAndTearAmount(analWTReduction)
        ApplyReducedOralAbuseWearAndTearAmount(oralWTReduction * 2); double the reduction on oral-abuse so face textures change faster

        LogAllWearAndTear()
        UpdateWearTearEffects()
        UpdateAbuseTextures(increasingAbuse=False)
        SetWTMorphs()
		
        _lastVaginalSexPass += 1
        _lastAnalSexPass += 1
        _lastOralSexPass += 1

        If (_vaginalWearTear <= 1 && _analWearTear <= 1 && _oralWearTear <= 1)
            If GetActor() == PlayerRef
                HealPlayer()
            Else
                CleanupAndClearTracking()
            EndIf
        EndIf
    EndFunction

    Function CleanupAndClearTracking()
        ; Remove textures / spells / morphs while we are STILL in the Tracking state - the
        ; Remove*/DispellAllSpells helpers are Tracking-scoped and resolve to no-op stubs once
        ; we transition into the ClearTracking state, so cleanup must happen before the GoToState.
        Actor anActor = GetActor()
        If anActor
            RemoveAllAbuseTextures(anActor, True)
            StopLacrimaTears(anActor)
            DispellAllSpells(anActor)
            ClearWTMorphs()
        EndIf
        GoToState("ClearTracking")
    EndFunction

    Function LogAllWearAndTear()
        If !Config.DebugMessagesEnabled
            Return
        EndIf
        Debug("Vaginal=" + _vaginalState + "(" + _vaginalWearTear +")")
        Debug("- AbuseVaginal=" + _abuseVaginalState + "(" + _abuseVaginalWearTear + ")")
        Debug("- CreatureAbuseVaginal=" + _creatureAbuseVaginalState + "(" + _creatureAbuseVaginalWearTear + ")")
        Debug("- DaedricAbuseVaginal=" + _daedricAbuseVaginalState + "(" + _daedricAbuseVaginalWearTear + ")")

        Debug("Anal=" + AnalWearTearState + "(" + AnalWearTear +")")
        Debug("- AbuseAnal=" + _abuseAnalState + "(" + _abuseAnalWearTear + ")")
        Debug("- CreatureAbuseAnal=" + _creatureAbuseAnalState + "(" + _creatureAbuseAnalWearTear + ")")
        Debug("- DaedricAbuseAnal=" + _daedricAbuseAnalState + "(" + _daedricAbuseAnalWearTear + ")")

        Debug("Oral=" + OralWearTearState + "(" + OralWearTear +")")
        Debug("- AbuseOral=" + _abuseOralState + "(" + _abuseOralWearTear + ")")
        Debug("- CreatureAbuseOral=" + _creatureAbuseOralState + "(" + _creatureAbuseOralWearTear + ")")
        Debug("- DaedricAbuseOral=" + _daedricAbuseOralState + "(" + _daedricAbuseOralWearTear + ")")
        Debug("- avg Abuse = " + AverageAbuseState)
        Debug("- avg Creature Abuse = " + AverageCreatureAbuseState)
        Debug("- avg Daedric Abuse = " + AverageDaedricAbuseState)
    EndFunction

    Function IncreaseVaginalWearAndTear(Int amountApplied)
        If !GuardWearTearEnabled("IncreaseVaginalWearAndTear", amountApplied)
            Return
        EndIf

        Int oldWearAndTearState = _vaginalState
        
        _vaginalWearTear = CalculateIncreasedWearTearValue(amountApplied, _vaginalWearTear)
        _vaginalState = Apropos2Util.MapWearTearAmountToState(_vaginalWearTear)
        
        LogWearTearChange("vaginal", _vaginalWearTear, _vaginalState)
        SendWearTearStateChanged(GetActor(), "Vaginal", oldWearAndTearState, _vaginalState)

        Int change = _vaginalState - oldWearAndTearState

        If change > 0 && _vaginalState > 0
            String effectiveVoice = Config.GetEffectiveNarrativeVoice(GetActor() == PlayerRef)
            DisplayWearTearChangedMessage("Increased", effectiveVoice, "Vaginal")
        EndIf

        _lastVaginalSexPass = 0
    EndFunction

    Function IncreaseVaginalAbuseWearAndTear(Int amountApplied, Bool isRapeOrAggressive, Bool isDaedricCreatureOrDremora, Bool isCreature)
        If isRapeOrAggressive && Config.EnableSkinTextures

            Debug("AproposActorAlias.IncreaseVaginalAbuseWearAndTear("+amountApplied+","+isRapeOrAggressive+","+isDaedricCreatureOrDremora+","+isCreature+")")
                     
            Int oldAbuseVaginalState = _abuseVaginalState

            _abuseVaginalWearTear = CalculateIncreasedWearTearValue(amountApplied, _abuseVaginalWearTear)
            _abuseVaginalState = Apropos2Util.MapWearTearAmountToState(_abuseVaginalWearTear)
            _lacrimaAbusePending = True
            LogWearTearChange("abuse-vaginal", _abuseVaginalWearTear, _abuseVaginalState)

            If isCreature && Config.EnableCutScratches

                Int oldCreatureAbuseVaginalState = _creatureAbuseVaginalState
                _creatureAbuseVaginalWearTear = CalculateIncreasedWearTearValue(amountApplied, _creatureAbuseVaginalWearTear)
                _creatureAbuseVaginalState = Apropos2Util.MapWearTearAmountToState(_creatureAbuseVaginalWearTear)
                LogWearTearChange("creature-abuse-vaginal", _creatureAbuseVaginalWearTear, _creatureAbuseVaginalState)

            EndIf

            If isDaedricCreatureOrDremora && Config.EnableDaedricScars

                Int oldDaedricAbuseVaginalState = _daedricAbuseVaginalState
                _daedricAbuseVaginalWearTear = CalculateIncreasedWearTearValue(amountApplied, _daedricAbuseVaginalWearTear)
                _daedricAbuseVaginalState = Apropos2Util.MapWearTearAmountToState(_daedricAbuseVaginalWearTear)
                LogWearTearChange("daedric-abuse-vaginal", _daedricAbuseVaginalWearTear, _daedricAbuseVaginalState)                

            EndIf
        EndIf

    EndFunction    

    Function ApplyReducedVaginalWearAndTearAmount(Int amountApplied)
        If !GuardWearTearEnabled("ApplyReducedVaginalWearAndTearAmount", amountApplied)
            Return
        EndIf

        Int oldWearAndTearState = _vaginalState
        
        _vaginalWearTear = CalculateReducedWearTearValue(amountApplied, _vaginalWearTear)
        _vaginalState = Apropos2Util.MapWearTearAmountToState(_vaginalWearTear)
        LogWearTearChange("vaginal", _vaginalWearTear, _vaginalState)
        SendWearTearStateChanged(GetActor(), "Vaginal", oldWearAndTearState, _vaginalState)

        Int change = _vaginalState - oldWearAndTearState

        If change < 0 && _vaginalState > 0
            String effectiveVoice = Config.GetEffectiveNarrativeVoice(GetActor() == PlayerRef)
            DisplayWearTearChangedMessage("Reduced", effectiveVoice, "Vaginal")
        EndIf
    EndFunction

    Function ApplyReducedVaginalAbuseWearAndTearAmount(Int amountApplied)
        If !Config.EnableSkinTextures
            Return
        EndIf

        Debug("AproposActorAlias.ApplyReducedVaginalWearAndTearAmount("+amountApplied+")")
                 
        Int oldAbuseVaginalState = _abuseVaginalState

        _abuseVaginalWearTear = CalculateReducedWearTearValue(amountApplied, _abuseVaginalWearTear)
        _abuseVaginalState = Apropos2Util.MapWearTearAmountToState(_abuseVaginalWearTear)
        LogWearTearChange("abuse-vaginal", _abuseVaginalWearTear, _abuseVaginalState)

        If Config.EnableCutScratches

            Int oldCreatureAbuseVaginalState = _creatureAbuseVaginalState
            _creatureAbuseVaginalWearTear = CalculateReducedWearTearValue(amountApplied, _creatureAbuseVaginalWearTear)
            _creatureAbuseVaginalState = Apropos2Util.MapWearTearAmountToState(_creatureAbuseVaginalWearTear)
            LogWearTearChange("creature-abuse-vaginal", _creatureAbuseVaginalWearTear, _creatureAbuseVaginalState)
		EndIf

        If Config.EnableDaedricScars

            Int oldDaedricAbuseVaginalState = _daedricAbuseVaginalState
            _daedricAbuseVaginalWearTear = CalculateReducedWearTearValue(amountApplied, _daedricAbuseVaginalWearTear)
            _daedricAbuseVaginalState = Apropos2Util.MapWearTearAmountToState(_daedricAbuseVaginalWearTear)
            LogWearTearChange("daedric-abuse-vaginal", _daedricAbuseVaginalWearTear, _daedricAbuseVaginalState)                

        EndIf
    EndFunction

    Function IncreaseAnalWearAndTear(Int amountApplied)
        If !GuardWearTearEnabled("ApplyIncreasedAnalWearAndTearAmount", amountApplied)
            Return
        EndIf

        Int oldWearAndTearState = _analState
        
        _analWearTear = CalculateIncreasedWearTearValue(amountApplied, _analWearTear)
        _analState = Apropos2Util.MapWearTearAmountToState(_analWearTear)
        
        LogWearTearChange("anal", _analWearTear, _analState)
        SendWearTearStateChanged(GetActor(), "Anal", oldWearAndTearState, _analState)

        Int change = _analState - oldWearAndTearState

        If change > 0 && _analState > 0
            String effectiveVoice = Config.GetEffectiveNarrativeVoice(GetActor() == PlayerRef)
            DisplayWearTearChangedMessage("Increased", effectiveVoice, "Anal")
        EndIf            
        
        _lastAnalSexPass = 0
    EndFunction

    Function IncreaseAnalAbuseWearAndTear(Int amountApplied, Bool isRapeOrAggressive, Bool isDaedricCreatureOrDremora, Bool isCreature)
        If isRapeOrAggressive && Config.EnableSkinTextures

            Debug("AproposActorAlias.IncreaseAnalAbuseWearAndTear("+amountApplied+","+isRapeOrAggressive+","+isDaedricCreatureOrDremora+","+isCreature+")")

            Int oldAbuseAnalState = _abuseAnalState

            _abuseAnalWearTear = CalculateIncreasedWearTearValue(amountApplied, _abuseAnalWearTear)
            _abuseAnalState = Apropos2Util.MapWearTearAmountToState(_abuseAnalWearTear)
            _lacrimaAbusePending = True
            LogWearTearChange("abuse-anal", _abuseAnalWearTear, _abuseAnalState)

            If isCreature && Config.EnableCutScratches

                Int oldCreatureAbuseAnalState = _creatureAbuseAnalState
                _creatureAbuseAnalWearTear = CalculateIncreasedWearTearValue(amountApplied, _creatureAbuseAnalWearTear)
                _creatureAbuseAnalState = Apropos2Util.MapWearTearAmountToState(_creatureAbuseAnalWearTear)
                LogWearTearChange("creature-abuse-anal", _creatureAbuseAnalWearTear, _creatureAbuseAnalState)

            EndIf

            If isDaedricCreatureOrDremora && Config.EnableDaedricScars

                Int oldDaedricAbuseAnalState = _daedricAbuseAnalState
                _daedricAbuseAnalWearTear = CalculateIncreasedWearTearValue(amountApplied, _daedricAbuseAnalWearTear)
                _daedricAbuseAnalState = Apropos2Util.MapWearTearAmountToState(_daedricAbuseAnalWearTear)
                LogWearTearChange("daedric-abuse-anal", _daedricAbuseAnalWearTear, _daedricAbuseAnalState)                
            EndIf
        EndIf                
    EndFunction    

    Function ApplyReducedAnalWearAndTearAmount(Int amountApplied)
        If !GuardWearTearEnabled("ApplyReducedAnalWearAndTearAmount", amountApplied)
            Return
        EndIf

        Int oldWearAndTearState = _analState
        
        _analWearTear = CalculateReducedWearTearValue(amountApplied, _analWearTear)
        _analState = Apropos2Util.MapWearTearAmountToState(_analWearTear)
        LogWearTearChange("anal", _analWearTear, _analState)  
        SendWearTearStateChanged(GetActor(), "Anal", oldWearAndTearState, _analState)

        Int change = _analState - oldWearAndTearState

        If change < 0 && _analState > 0
            String effectiveVoice = Config.GetEffectiveNarrativeVoice(GetActor() == PlayerRef)
            DisplayWearTearChangedMessage("Reduced", effectiveVoice, "Anal")
        EndIf        
    EndFunction

    Function ApplyReducedAnalAbuseWearAndTearAmount(Int amountApplied)
        If !Config.EnableSkinTextures
            Return
        EndIf

        Debug("AproposActorAlias.ApplyReducedAnalAbuseWearAndTearAmount("+amountApplied+")")

        Int oldAbuseAnalState = _abuseAnalState

        _abuseAnalWearTear = CalculateReducedWearTearValue(amountApplied, _abuseAnalWearTear)
        _abuseAnalState = Apropos2Util.MapWearTearAmountToState(_abuseAnalWearTear)
        LogWearTearChange("abuse-anal", _abuseAnalWearTear, _abuseAnalState)

        If Config.EnableCutScratches

            Int oldCreatureAbuseAnalState = _creatureAbuseAnalState
            _creatureAbuseAnalWearTear = CalculateReducedWearTearValue(amountApplied, _creatureAbuseAnalWearTear)
            _creatureAbuseAnalState = Apropos2Util.MapWearTearAmountToState(_creatureAbuseAnalWearTear)
            LogWearTearChange("creature-abuse-anal", _creatureAbuseAnalWearTear, _creatureAbuseAnalState)

        EndIf

        If Config.EnableDaedricScars

            Int oldDaedricAbuseAnalState = _daedricAbuseAnalState
            _daedricAbuseAnalWearTear = CalculateReducedWearTearValue(amountApplied, _daedricAbuseAnalWearTear)
            _daedricAbuseAnalState = Apropos2Util.MapWearTearAmountToState(_daedricAbuseAnalWearTear)
            LogWearTearChange("daedric-abuse-anal", _daedricAbuseAnalWearTear, _daedricAbuseAnalState)                
        EndIf
    EndFunction   

    Function IncreaseOralWearAndTear(Int amountApplied)
        If !GuardWearTearEnabled("ApplyIncreasedOralWearAndTearAmount", amountApplied)
            Return
        EndIf

        Int oldWearAndTearState = _oralState
        
        _oralWearTear = CalculateIncreasedWearTearValue(amountApplied, _oralWearTear)
        _oralState = Apropos2Util.MapWearTearAmountToState(_oralWearTear)
        
        LogWearTearChange("oral", _oralWearTear, _oralState)
        SendWearTearStateChanged(GetActor(), "Oral", oldWearAndTearState, _oralState)

        Int change = _oralState - oldWearAndTearState

        If change > 0 && _oralState > 0
            String effectiveVoice = Config.GetEffectiveNarrativeVoice(GetActor() == PlayerRef)
            DisplayWearTearChangedMessage("Increased", effectiveVoice, "Oral")
        EndIf 
        
        _lastOralSexPass = 0
    EndFunction

    Function IncreaseOralAbuseWearAndTear(Int amountApplied, Bool isRapeOrAggressive, Bool isDaedricCreatureOrDremora, Bool isCreature)
        If isRapeOrAggressive && Config.EnableSkinTextures

            Debug("AproposActorAlias.IncreaseOralAbuseWearAndTear("+amountApplied+","+isRapeOrAggressive+","+isDaedricCreatureOrDremora+","+isCreature+")")

            Int oldAbuseOralState = _abuseOralState

            _abuseOralWearTear = CalculateIncreasedWearTearValue(amountApplied, _abuseOralWearTear)
            _abuseOralState = Apropos2Util.MapWearTearAmountToState(_abuseOralWearTear)
            _lacrimaAbusePending = True
            LogWearTearChange("abuse-oral", _abuseOralWearTear, _abuseOralState)

            If isCreature && Config.EnableCutScratches

                Int oldCreatureAbuseOralState = _creatureAbuseOralState
                _creatureAbuseOralWearTear = CalculateIncreasedWearTearValue(amountApplied, _creatureAbuseOralWearTear)
                _creatureAbuseOralState = Apropos2Util.MapWearTearAmountToState(_creatureAbuseOralWearTear)
                LogWearTearChange("creature-abuse-oral", _creatureAbuseOralWearTear, _creatureAbuseOralState)

            EndIf

            If isDaedricCreatureOrDremora && Config.EnableDaedricScars

                Int oldDaedricAbuseOralState = _daedricAbuseOralState
                _daedricAbuseOralWearTear = CalculateIncreasedWearTearValue(amountApplied, _daedricAbuseOralWearTear)
                _daedricAbuseOralState = Apropos2Util.MapWearTearAmountToState(_daedricAbuseOralWearTear)
                LogWearTearChange("daedric-abuse-oral", _daedricAbuseOralWearTear, _daedricAbuseOralState)                

            EndIf
        EndIf                
    EndFunction    

    Function ApplyReducedOralWearAndTearAmount(Int amountApplied)
        If !GuardWearTearEnabled("ApplyReducedOralWearAndTearAmount", amountApplied)
            Return
        EndIf

        Int oldWearAndTearState = _oralState

        _oralWearTear = CalculateReducedWearTearValue(amountApplied, _oralWearTear)
        _oralState = Apropos2Util.MapWearTearAmountToState(_oralWearTear)
        LogWearTearChange("oral", _oralWearTear, _oralState)  
        SendWearTearStateChanged(GetActor(), "Oral", oldWearAndTearState, _oralState)

        Int change = _oralState - oldWearAndTearState

        If change < 0 && _oralState > 0
            String effectiveVoice = Config.GetEffectiveNarrativeVoice(GetActor() == PlayerRef)
            DisplayWearTearChangedMessage("Reduced", effectiveVoice, "Oral")
        EndIf         
    EndFunction     

    Function ApplyReducedOralAbuseWearAndTearAmount(Int amountApplied)
        If !Config.EnableSkinTextures
            Return
        EndIf

        Debug("AproposActorAlias.ApplyReducedOralAbuseWearAndTearAmount("+amountApplied+")")

        Int oldAbuseOralState = _abuseOralState

        _abuseOralWearTear = CalculateReducedWearTearValue(amountApplied, _abuseOralWearTear)
        _abuseOralState = Apropos2Util.MapWearTearAmountToState(_abuseOralWearTear)
        LogWearTearChange("abuse-oral", _abuseOralWearTear, _abuseOralState)

        If Config.EnableCutScratches

            Int oldCreatureAbuseOralState = _creatureAbuseOralState
            _creatureAbuseOralWearTear = CalculateReducedWearTearValue(amountApplied, _creatureAbuseOralWearTear)
            _creatureAbuseOralState = Apropos2Util.MapWearTearAmountToState(_creatureAbuseOralWearTear)
            LogWearTearChange("creature-abuse-oral", _creatureAbuseOralWearTear, _creatureAbuseOralState)

        EndIf

        If Config.EnableDaedricScars

            Int oldDaedricAbuseOralState = _daedricAbuseOralState
            _daedricAbuseOralWearTear = CalculateReducedWearTearValue(amountApplied, _daedricAbuseOralWearTear)
            _daedricAbuseOralState = Apropos2Util.MapWearTearAmountToState(_daedricAbuseOralWearTear)
            LogWearTearChange("daedric-abuse-oral", _daedricAbuseOralWearTear, _daedricAbuseOralState)                

        EndIf
    EndFunction    

    Int Function AddTattoo(Actor anActor, String name, String texture, String section, String area, Int slot, Int colorTint = -1)
        ; AddTattoo(anActor, "Sob 2", "Sob Tears\\sob_2.dds", "Tears", "Face", slot)
        If colorTint == -1 
            colorTint = Config.TatsColorTint
        EndIf
        ; The map built below keeps the path that was actually applied, so the Remove*Textures
        ; calls still match it after the swap.
        texture = ResolveTattooTexture(anActor, texture)
        Int map = RetainedMap4Pair("name", name, "texture", texture, "section", section, "area", area)
        JMap.setInt(map, "color", colorTint)
        If Config.TraceMessagesEnabled
            Debug("AddTattoo, calling add_tattoo")
            Debug("... section : " + section)
            Debug("... area : " + area)
            Debug("... name : " + name)
            Debug("... texture : " + texture)
            Debug("... slot : " + slot)
            Debug("... color: " + colorTint)
            Debug("... actor : " + anActor.GetDisplayName())
        EndIf    
        If Slavetats.add_tattoo(anActor, map, slot)
            Debug("Failed to add tattoo")
        EndIf
        Return map
    EndFunction

    Function ApplyConsumable(Form consumable)

        Int healAmount = 0
        String name = consumable.GetName()
        Bool ingredientOrPotion = False
        If consumable As Potion
            Debug("Drank a healing potion: " + name)
            ingredientOrPotion = True
        ElseIf consumable As Ingredient
            Debug("Ate an healing ingredient: " + name)
            ingredientOrPotion = True
        EndIf

        If !ingredientOrPotion
            Return
        EndIf
        
        healAmount = Config.Database.GetWearTearConsumableHealAmount(name)

        If healAmount == 0 
            Return
        EndIf

        ApplyReducedVaginalWearAndTearAmount(healAmount)
        ApplyReducedAnalWearAndTearAmount(healAmount)
        ApplyReducedOralWearAndTearAmount(healAmount)

        ApplyReducedVaginalAbuseWearAndTearAmount(healAmount)
        ApplyReducedAnalAbuseWearAndTearAmount(healAmount)
        ApplyReducedOralAbuseWearAndTearAmount(healAmount)
        ApplyEffectsAndTextures(increasingAbuse=False)

        If Config.ConsumablesIncreaseArousal 
            Actor anActor = GetActor()
            Int arousal = Config.Database.GetScaledArousalAmountForConsumable(name)
            UpdateActorArousalExposure(anActor, arousal As Float)
            sslBaseVoice voice = SexLab.PickVoice(anActor)
            voice.Moan(anActor, 10, False)
        EndIf        
    EndFunction    

    Event OnEndState()
    EndEvent        
    
    Event OnDeath(Actor akKiller)
        GoToState("ReadyForTracking")
    EndEvent
EndState

State ClearTracking
    Event OnBeginState()
        Debug("ClearTracking.OnBeginState")
        UnregisterForUpdate()

        Actor anActor = GetActor()

        If anActor
            RemoveAllAbuseTextures(anActor, True)
            StopLacrimaTears(anActor)
            DispellAllSpells(anActor)
			ClearWTMorphs()
            SendWearTearStateChanged(anActor, "Oral", _oralState, 0)
            SendWearTearStateChanged(anActor, "Anal", _analState, 0)
            SendWearTearStateChanged(anActor, "Vaginal", _vaginalState, 0)
        EndIf

        ResetWearTearValues()

        _currentHour = 0
        _lastGameTime = 0.0

        GoToState("ReadyForTracking")
    EndEvent
    
    Event OnEndState()
        
    EndEvent
    
    Event OnUpdate()
        
    EndEvent
EndState

String Function TestIsAlive()
    Return "Alive"
EndFunction

Function LogWearTearChange(String type, Int wearTearValue, Int wearTearState)
    If Config.DebugMessagesEnabled
        LogActor(ActorRef, type + " Wear & Tear = " + wearTearValue + " (value) " + wearTearState + " (state)")
    EndIf  
EndFunction

; Tells other mods that a body part's wear and tear stage changed, so a HUD
; (SL Widgets) can follow it at once instead of polling the stage properties.
; Sent from the actor: sender = the actor, strArg = "Vaginal" / "Anal" /
; "Oral", numArg = the new stage, the value of that body part's
; ...WearTearState property. Only on a real change.
Function SendWearTearStateChanged(Actor anActor, String bodyPart, Int oldState, Int newState)
    If anActor && oldState != newState
        anActor.SendModEvent("Apropos2WearTearChanged", bodyPart, newState as Float)
    EndIf
EndFunction

Function SendDisplayWearAndTearChangeEvent(String change, Actor anActor, String effectiveVoice, String bodyPart)
    Int eid = ModEvent.Create("APR2_DisplayWearAndTearChange")
    ModEvent.PushString(eid, change)
    ModEvent.PushForm(eid, anActor)
    ModEvent.PushString(eid, effectiveVoice)
    ModEvent.PushString(eid, bodyPart)
    ModEvent.Send(eid)
EndFunction

Bool Function GuardWearTearEnabled(String label, Int amount)
    If amount == 0
        Return False
    EndIf

    If !Config.WearAndTearEnabled
        Return False
    EndIf
    
    If ActorRef != PlayerRef && !Config.NPCWearAndTearEnabled
        Debug("NPC W&T disabled and this is not the player")
        Return False
    EndIf    
    
    If Config.TraceMessagesEnabled
        LogActor(ActorRef, label + "(" + amount + ")" )
    EndIf    
    
    Return True
EndFunction

Int Function CalculateIncreasedWearTearValue(Int amountApplied, Int wearTearAmount)
    If Config.TraceMessagesEnabled
        Log("CalculateIncreasedWearTearValue(" + amountApplied + "," + wearTearAmount + ")")
    EndIf
    Int range = amountApplied / 5
    Int randomAmount = Utility.RandomInt(-range, range) + amountApplied
    Return SslUtility.ClampInt(wearTearAmount + randomAmount, 0, Config.MaxWearTearAmount)
EndFunction

Int Function CalculateReducedWearTearValue(Int amountApplied, Int wearTearAmount)
    Int range = amountApplied / 5
    Int randomAmount = Utility.RandomInt(-range, range) + amountApplied
    If amountApplied > wearTearAmount
        wearTearAmount = 1
    ElseIf amountApplied < wearTearAmount
        wearTearAmount -= randomAmount
    EndIf
    Return SslUtility.ClampInt(wearTearAmount, 0, Config.MaxWearTearAmount)
EndFunction

Function LogAllWearAndTear()
    Debug("Attempts to call LogAllWearAndTear while in empty state. Should be called in ReadyForTracking state")
    ; Specifically do nothing in the default state     
EndFunction

Function UpdateWearTearEffects()
    Debug("Attempts to call ApplyWearTearEffects while in empty state. Should be called in ReadyForTracking state")
    ; Specifically do nothing in the default state  
EndFunction

Function UpdateAbuseTextures(bool increasingAbuse)
    Debug("Attempts to call ApplyAbuseTextures while in empty state. Should be called in ReadyForTracking state")
    ; Specifically do nothing in the default state  
EndFunction

Function IncreaseVaginalWearAndTear(Int amountApplied)
    Debug("Attempts to call IncreaseVaginalWearAndTear while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state
EndFunction

Function IncreaseVaginalAbuseWearAndTear(Int amountApplied, Bool isRapeOrAggressive, Bool isDaedricCreatureOrDremora, Bool isCreature)
    Debug("Attempts to call IncreaseVaginalAbuseWearAndTear while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state
EndFunction

Function IncreaseAnalWearAndTear(Int amountApplied)
    Debug("Attempts to call IncreaseAnalWearAndTear while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state
EndFunction

Function IncreaseAnalAbuseWearAndTear(Int amountApplied, Bool isRapeOrAggressive, Bool isDaedricCreatureOrDremora, Bool isCreature)
    Debug("Attempts to call IncreaseAnalAbuseWearAndTear while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state
EndFunction

Function IncreaseOralWearAndTear(Int amountApplied)
    Debug("Attempts to call IncreaseOralWearAndTear while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state
EndFunction

Function IncreaseOralAbuseWearAndTear(Int amountApplied, Bool isRapeOrAggressive, Bool isDaedricCreatureOrDremora, Bool isCreature)
    Debug("Attempts to call IncreaseOralAbuseWearAndTear while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state
EndFunction

Function Track(Actor anActor, Int actorSlot)
    Debug("Attempts to call Track while in empty state. Should be called in ReadyForTracking state")
    ; Specifically do nothing in the default state
EndFunction

Function DisplayWearTearChangedMessage(String change, String effectiveVoice, String bodyPart, Bool scheduled = False)
    Debug("Attempts to call DisplayWearTearChangedMessage while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state    
EndFunction

Function DegradeWearAndTear()
    Debug("Attempts to call DegradeWearAndTear while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state    
EndFunction

Int Function AddTattoo(Actor anActor, String name, String texture, String section, String area, Int slot, Int colorTint = -1)
    Debug("Attempts to call AddTattoo while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state    
    Return -1
EndFunction

; Lacrima's stand-in for the 'Tears & Sobs' and 'Mascara Smears' face textures: the actor
; cries, harder and longer the higher the average abuse level. Levels 1 to 3 are the
; 'Mascara Smears' range (a short, light cry that leaves running mascara), 4 to 9 the
; 'Tears & Sobs' range; each follows its own MCM switch, like the textures it replaces.
; Script level, not Tracking state: a plain helper the state functions call.
Function CryWithLacrima(Actor anActor, Int metric)
    If metric <= 0 || !anActor
        Return
    ElseIf metric <= 3
        If !Config.EnableMascaraSmears
            Return
        EndIf
    ElseIf !Config.EnableTearsAndSobs
        Return
    EndIf
    If metric > 9
        metric = 9
    EndIf
    Float intensity = 0.1 + 0.1 * metric ; 0.2 at level 1, 1.0 at level 9
    Int streams = 1 + (metric - 1) / 3 ; points per eye the tears start from: 1, 2 or 3
    Float seconds = Config.LacrimaCrySeconds * (0.25 + 0.75 * (metric - 1) / 8.0)
    Float mascara = -1.0 ; Lacrima's own setting decides
    If Config.EnableMascaraSmears
        mascara = 1.0
    EndIf
    Debug("Lacrima: " + anActor.GetDisplayName() + " cries at abuse level " + metric + ", intensity " + intensity + ", " + seconds + " s, " + streams + " streams, mascara " + mascara)
    Lacrima.CryEx(anActor, intensity, seconds, streams, mascara)
    _lacrimaCrying = True
EndFunction

; Ends a crying this alias started (another mod's crying is left alone) and dries the
; face, mascara included. Called where the face textures are removed for good.
Function StopLacrimaTears(Actor anActor)
    If !_lacrimaCrying
        Return
    EndIf
    _lacrimaCrying = False
    If anActor && Config.CheckSystemComponent("Lacrima")
        Lacrima.StopCrying(anActor, True)
        Lacrima.WipeTears(anActor)
    EndIf
EndFunction

; Zeroes every wear and tear and abuse value and state, and what goes with them. The
; caller removes the effects first (textures, spells, morphs, tears).
Function ResetWearTearValues()
    _oralState = 0
    _oralWearTear = 0
    _lastOralSexPass = 0

    _analState = 0
    _analWearTear = 0
    _lastAnalSexPass = 0

    _vaginalState = 0
    _vaginalWearTear = 0
    _lastVaginalSexPass = 0

    _abuseVaginalWearTear = 0
    _abuseAnalWearTear = 0
    _abuseOralWearTear = 0

    _abuseVaginalState = 0
    _abuseAnalState = 0
    _abuseOralState = 0
    _lacrimaAbusePending = False

    _creatureAbuseVaginalWearTear = 0
    _creatureAbuseAnalWearTear = 0
    _creatureAbuseOralWearTear = 0

    _creatureAbuseVaginalState = 0
    _creatureAbuseAnalState = 0
    _creatureAbuseOralState = 0

    _daedricAbuseVaginalWearTear = 0
    _daedricAbuseAnalWearTear = 0
    _daedricAbuseOralWearTear = 0

    _daedricAbuseVaginalState = 0
    _daedricAbuseAnalState = 0
    _daedricAbuseOralState = 0

    _deferredWTChange = ""
    _deferredWTChangeEffectiveVoice = ""
    _deferredWTChangeBodyPart = ""

    _lastActiveActorArousal = 0
EndFunction

; True while anything is left to heal: a wear and tear or abuse value, a stage, or a
; Lacrima cry this alias started.
Bool Function HasWearTearLeft()
    If _vaginalWearTear > 0 || _analWearTear > 0 || _oralWearTear > 0
        Return True
    ElseIf _vaginalState > 0 || _analState > 0 || _oralState > 0
        Return True
    ElseIf _abuseVaginalWearTear > 0 || _abuseAnalWearTear > 0 || _abuseOralWearTear > 0
        Return True
    ElseIf _creatureAbuseVaginalWearTear > 0 || _creatureAbuseAnalWearTear > 0 || _creatureAbuseOralWearTear > 0
        Return True
    ElseIf _daedricAbuseVaginalWearTear > 0 || _daedricAbuseAnalWearTear > 0 || _daedricAbuseOralWearTear > 0
        Return True
    EndIf
    Return _lacrimaCrying
EndFunction

; A healed NPC leaves tracking (CleanupAndClearTracking), but the player keeps the slot:
; the same cleanup and reset, without leaving the Tracking state, so a scene that starts
; meanwhile can not track the player in a second slot. Called from the Tracking state,
; where the Tracking-scoped helpers below have their real bodies.
Function HealPlayer()
    If !HasWearTearLeft()
        Return
    EndIf
    Actor anActor = GetActor()
    If !anActor
        Return
    EndIf
    Log("The player has healed; clearing their wear and tear, keeping them tracked")
    RemoveAllAbuseTextures(anActor, True)
    StopLacrimaTears(anActor)
    DispellAllSpells(anActor)
    ClearWTMorphs()
    SendWearTearStateChanged(anActor, "Oral", _oralState, 0)
    SendWearTearStateChanged(anActor, "Anal", _analState, 0)
    SendWearTearStateChanged(anActor, "Vaginal", _vaginalState, 0)
    ResetWearTearValues()
EndFunction

; UBE (Ultimate Body Enhancer) races have their own body and head UVs, so the stock abuse textures
; land in the wrong place on them. Converted copies of every texture sit in a parallel folder,
; slavetats\Apropos2_UBE, with the same sub-paths; all other races keep the stock path.
String Function ResolveTattooTexture(Actor anActor, String texture)
    If IsUbeActor(anActor)
        String ubeTexture = "Apropos2_UBE\\" + texture
        ; SlaveTats refuses a tattoo whose texture is not a loose file, so without the
        ; UBE copy on disk the stock texture is the better result
        If JContainers.fileExistsAtPath("Data\\Textures\\Actors\\Character\\slavetats\\" + ubeTexture)
            Return ubeTexture
        EndIf
    EndIf
    Return texture
EndFunction

; True when the actor's race comes from UBE_AllRace.esp. Tested by load-order index rather than by
; listing the races, so new UBE races need no change here. The plugin must not be ESL-flagged
; (it is not as shipped): a light plugin has no index of its own in the top byte.
Bool Function IsUbeActor(Actor anActor)
    If !anActor
        Return False
    EndIf
    Int ubeIndex = Game.GetModByName("UBE_AllRace.esp")
    If ubeIndex == 255
        Return False
    EndIf
    Race actorRace = anActor.GetRace()
    If !actorRace
        Return False
    EndIf
    Return Math.LogicalAnd(Math.RightShift(actorRace.GetFormID(), 24), 0xFF) == ubeIndex
EndFunction

Function ApplyReducedVaginalWearAndTearAmount(Int amountApplied)
    Debug("Attempts to call ApplyReducedVaginalWearAndTearAmount while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state        
EndFunction

Function ApplyReducedVaginalAbuseWearAndTearAmount(Int amountApplied)
    Debug("Attempts to call ApplyReducedVaginalWearAndTearAmount while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state        
EndFunction

Function ApplyReducedAnalWearAndTearAmount(Int amountApplied)
    Debug("Attempts to call ApplyReducedVaginalWearAndTearAmount while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state      
EndFunction

Function ApplyReducedAnalAbuseWearAndTearAmount(Int amountApplied)
    Debug("Attempts to call ApplyReducedAnalAbuseWearAndTearAmount while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state
EndFunction    

Function ApplyReducedOralWearAndTearAmount(Int amountApplied)
    Debug("Attempts to call ApplyReducedOralWearAndTearAmount while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state      
EndFunction

Function ApplyReducedOralAbuseWearAndTearAmount(Int amountApplied)
    Debug("Attempts to call ApplyReducedOralAbuseWearAndTearAmount while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state
EndFunction

Function DispellAllSpells(Actor anActor)
    Debug("Attempts to call DispellAllSpells while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state        
EndFunction

Function RemoveAllAbuseTextures(Actor anActor, Bool synchronize = False)
    Debug("Attempts to call RemoveAllAbuseTextures while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state        
EndFunction

Function RemoveAfterEffectsTextures(Actor anActor)
    Debug("Attempts to call RemoveAfterEffectsTextures while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state    
EndFunction

Function RemoveTearsSobsTextures(Actor anActor)
    Debug("Attempts to call RemoveTearsSobsTextures while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state       
EndFunction

Function RemoveCutsScratchesTextures(Actor anActor)
    Debug("Attempts to call RemoveCutsScratchesTextures while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state       
EndFunction

Function RemoveDaedricScarsTextures(Actor anActor)
    Debug("Attempts to call RemoveDaedricScarsTextures while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state       
EndFunction

Function RemoveMascaraSmearTextures(Actor anActor)
    Debug("Attempts to call RemoveMascaraSmearTextures while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state       
EndFunction

Function ApplyConsumable(Form consumable) 
    Debug("Attempts to call ApplyConsumable while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state       
EndFunction

Function ApplyEffectsAndTextures(Bool increasingAbuse)
    Debug("Attempts to call ApplyEffectsAndTextures while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state
EndFunction

Function CleanupAndClearTracking()
    ; Not in the Tracking state, so there is nothing tracked to clean up.
    Debug("CleanupAndClearTracking called in empty state - nothing to clean up")
EndFunction

Function DoDisplayWearTearChangedMessage(Actor anActor, String change, String effectiveVoice, String bodyPart)
    Debug("Attempts to call DoDisplayWearTearChangedMessage while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state     
EndFunction

Function ProcessOrgasm(SslThreadController thread, Actor activeActor, Bool hasVictimOrAggressive, String damageClass, String[] bodyPartsAffected)
    Debug("Attempts to call ProcessOrgasm while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state       
EndFunction

Function ProcessStageStart(Actor[] all_actors)
    Debug("Attempts to call ProcessStageStart while in empty state. Should be called in Tracking state")
    ; Specifically do nothing in the default state       
EndFunction

Function CheckLibLoaded(Form frm, String msg)
    If !frm
        Debug(msg + " did not load!")
    EndIf
EndFunction

Function Setup()
    ; Reset function Libraries - SexLabQuestFramework
    If !Config || !Descriptions || !Database || !Framework
        Form api = GetFramework()
        If api
            Config        = api As Apropos2SystemConfig
            Descriptions  = api As Apropos2Descriptions
            Database      = api As Apropos2DescriptionDb
            Framework     = api As Apropos2Framework

            CheckLibLoaded(Config, "Config")
            CheckLibLoaded(Descriptions, "Descriptions")
            CheckLibLoaded(Database, "Database")
            CheckLibLoaded(Framework, "Framework")
        EndIf
        
        If !SexLab
            SexLab = GetSexLab()
        EndIf        

        If !SlaUtil
            SlaUtil = GetSLA()
        EndIf

    EndIf
    PlayerRef = Game.GetPlayer()
    GotoState("ReadyForTracking")
EndFunction

Function LogActor(Actor anActor, String msg)
    Config.LogActor(anActor, msg, Source="Apropos2ActorAlias")
EndFunction

Function DebugActor(Actor anActor, String msg)
    Config.DebugActor(anActor, msg, Source="Apropos2ActorAlias")
EndFunction

Function Log(String msg)
    Config.Log(msg, Source="Apropos2ActorAlias")
EndFunction

Function Debug(String msg)
    Config.Debug(msg, Source="Apropos2ActorAlias")
EndFunction

; Every scene, orgasm and degrade period comes through here, mostly with the levels unchanged.
; UpdateModelWeight rebuilds the whole body, so it only runs when a value really changes. What
; is on the body is asked from RaceMenu, not remembered here: the alias changes actors.
Function SetWTMorphs()
	if !Config.WearTearMorph
		return
	endif
	Actor anActor = GetActor()
	String fullPath = GenerateFullPath("WearAndTear_Morphs")
	If !anActor || !CheckFileExists(fullPath)
		Return
	EndIf
	int names = JValue.readFromFile(fullPath)
	If names == 0
		Return
	EndIf
	JValue.retain(names)
	; The file's top-level names are 3BA sliders. A UBE body has none of them: its own
	; sliders sit in the "ube" block, each with an optional "<slot>Scale" factor, since
	; UBE's Vagina_spread opens much wider at 1.0 than 3BA's Labiaspread + VaginaHole.
	int morphs = names
	If IsUbeActor(anActor)
		int ube = JMap.getObj(names, "ube")
		If ube
			morphs = ube
		EndIf
	EndIf
	Bool v1 = ChangeWTMorph(anActor, morphs, "v1", 0.111 * _vaginalState)
	Bool v2 = ChangeWTMorph(anActor, morphs, "v2", 0.111 * _vaginalState)
	Bool a1 = ChangeWTMorph(anActor, morphs, "a1", 0.111 * _analState)
	JValue.release(names)
	; without 3D nothing is lost: RaceMenu applies the stored morphs when the body loads
	If (v1 || v2 || a1) && anActor.Is3dLoaded()
		NiOverride.UpdateModelWeight(anActor)
	EndIf
EndFunction

; Sets the morph named at `slot` in the morphs map. True when it had another value before.
Bool Function ChangeWTMorph(Actor anActor, Int morphs, String slot, Float value)
	String morphName = JMap.getStr(morphs, slot)
	If morphName == ""
		Return False
	EndIf
	value = value * JMap.getFlt(morphs, slot + "Scale", 1.0)
	If Math.abs(NiOverride.GetBodyMorph(anActor, morphName, "WTMorph") - value) < 0.001
		Return False
	EndIf
	NiOverride.SetBodyMorph(anActor, morphName, "WTMorph", value)
	Return True
EndFunction

Function ClearWTMorphs()
	Actor anActor = GetActor()
	If !anActor || !NiOverride.HasBodyMorphKey(anActor, "WTMorph")
		Return
	EndIf
	NiOverride.ClearBodyMorphKeys(anActor,"WTMorph")
	If(anActor.Is3dLoaded())
		NiOverride.UpdateModelWeight(anActor)
	EndIf
EndFunction
