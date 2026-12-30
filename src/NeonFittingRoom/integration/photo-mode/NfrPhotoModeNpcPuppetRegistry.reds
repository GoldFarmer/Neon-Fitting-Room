module NeonFittingRoom

/**
 * Compiles this declaration only when its external provider is available.
  *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 */
@if(ModuleExists("EquipmentEx"))
import EquipmentEx.{OutfitSystem}

/**
 * Stores NFR-owned state on the extended native class.
  *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.31",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 */
@if(ModuleExists("EquipmentEx"))
@addField(PlayerPuppet)
private let m_nfrActivePhotoModeNpcPuppet: wref<gamePuppet>;

/**
 * Stores NFR-owned state on the extended native class.
  *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.31",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 */
@if(ModuleExists("EquipmentEx"))
@addField(PlayerPuppet)
private let m_nfrPhotoModeNpcPuppets: array<wref<gamePuppet>>;

/** Registers a concrete NPC Photo Mode puppet and makes it the active clothing target.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.31",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param puppet Concrete non-customizable Photo Mode puppet. @return None. @errors Null clears the target. */
@if(ModuleExists("EquipmentEx"))
@addMethod(PlayerPuppet)
public func RegisterNfrPhotoModeNpcPuppet(puppet: wref<gamePuppet>) -> Void {
  let index: Int32;
  this.m_nfrActivePhotoModeNpcPuppet = puppet;
  if !IsDefined(puppet) { return; }
  while index < ArraySize(this.m_nfrPhotoModeNpcPuppets) {
    if Equals(this.m_nfrPhotoModeNpcPuppets[index], puppet) { return; }
    index += 1;
  }
  ArrayPush(this.m_nfrPhotoModeNpcPuppets, puppet);
  let slot = this.m_nfrPendingNpcPickerSlot - 1;
  if slot >= 0 && slot < 3 {
    while ArraySize(this.m_nfrNpcPuppetsBySlot) <= slot {
      ArrayPush(this.m_nfrNpcPuppetsBySlot, null);
    }
    this.m_nfrNpcPuppetsBySlot[slot] = puppet;
    this.m_nfrPendingNpcPickerSlot = 0;
  }
}

/** Returns the active NPC Photo Mode puppet for target-specific controls.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.31",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param None. @return Current NPC target or null. @errors Released puppets resolve as null. */
@if(ModuleExists("EquipmentEx"))
@addMethod(PlayerPuppet)
public func GetNfrActivePhotoModeNpcPuppet() -> wref<gamePuppet> {
  return this.m_nfrActivePhotoModeNpcPuppet;
}

/** Selects an already-created Photo Mode NPC by the native EDIT CHARACTER option label.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.31",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param optionText Native attribute-68 label. @param optionData Native selector identity for traces.
 * @return True when a live registered puppet matched. @errors Ambiguous or absent labels retain the
 * current target and return false. */
@if(ModuleExists("EquipmentEx"))
@addMethod(PlayerPuppet)
public func SelectNfrPhotoModeNpcPuppet(optionText: String, optionData: Int32) -> Bool {
  let puppet: wref<gamePuppet>;
  let record: wref<Character_Record>;
  let displayName: String;
  if optionData >= 0 && optionData < ArraySize(this.m_nfrNpcPuppetsBySlot) {
    puppet = this.m_nfrNpcPuppetsBySlot[optionData];
    if IsDefined(puppet) {
      this.m_nfrActivePhotoModeNpcPuppet = puppet;
      return true;
    }
  }
  this.m_nfrActivePhotoModeNpcPuppet = null;
  let index: Int32 = ArraySize(this.m_nfrPhotoModeNpcPuppets) - 1;
  while index >= 0 {
    puppet = this.m_nfrPhotoModeNpcPuppets[index];
    if IsDefined(puppet) {
      record = TweakDBInterface.GetCharacterRecord(puppet.GetRecordID());
      if IsDefined(record) {
        displayName = GetLocalizedTextByKey(record.DisplayName());
        if Equals(StrLower(displayName), StrLower(optionText)) {
          this.m_nfrActivePhotoModeNpcPuppet = puppet;
          NfrLog.Trace(
            s"[PM-NPC-REGISTRY][ACTIVE] optionData=\(optionData) optionText=\(optionText) "
            + s"entity=\(EntityID.GetHash(puppet.GetEntityID())) "
            + s"record=\(TDBID.ToStringDEBUG(puppet.GetRecordID()))."
          );
          return true;
        }
      }
    }
    index -= 1;
  }
  NfrLog.Warn(
    s"[PM-NPC-REGISTRY][ACTIVE] No registered puppet matched optionData=\(optionData) "
    + s"optionText=\(optionText); cleared the clothing target."
  );
  return false;
}

/** Clears session-only NPC registry state during Photo Mode teardown.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.31",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param None. @return None. @errors None. */
@if(ModuleExists("EquipmentEx"))
@addMethod(PlayerPuppet)
public func ResetNfrPhotoModeNpcPuppets() -> Void {
  this.m_nfrActivePhotoModeNpcPuppet = null;
  ArrayClear(this.m_nfrPhotoModeNpcPuppets);
  ArrayClear(this.m_nfrNpcPuppetsBySlot);
  this.m_nfrPendingNpcPickerSlot = 0;
}

/** Registers Photo Mode's rendered NPC puppet without changing inventory.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.31",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param isCurrentPlayerObjectCustomizable Native source-character capability flag.
 * @return None. @errors Undefined source or preview puppets are logged without mutation. */
@if(ModuleExists("EquipmentEx"))
@wrapMethod(PhotoModePlayerEntityComponent)
private final func SetupInventory(isCurrentPlayerObjectCustomizable: Bool) -> Void {
  let owner: wref<gamePuppet>;
  let preview: wref<gamePuppet>;
  let player: wref<PlayerPuppet>;
  wrappedMethod(isCurrentPlayerObjectCustomizable);
  owner = this.GetOwner() as gamePuppet;
  preview = this.fakePuppet;
  NfrLog.Trace(
    s"[PM-NPC-REGISTRY][SETUP] componentCustomizable=\(this.customizable) "
    + s"currentPlayerCustomizable=\(isCurrentPlayerObjectCustomizable) "
    + this.DescribeNfrPhotoModeNpcPuppet("owner", owner) + " "
    + this.DescribeNfrPhotoModeNpcPuppet("preview", preview)
  );
  if !this.customizable && IsDefined(preview) {
    player = GetPlayer(preview.GetGame());
    if IsDefined(player) { player.RegisterNfrPhotoModeNpcPuppet(preview); }
  }
}

/** Formats stable runtime identity needed to distinguish Photo Mode puppet instances.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.31",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param role Relationship to the component. @param puppet Candidate puppet.
 * @return Compact identity string. @errors Missing puppets are reported as undefined. */
@if(ModuleExists("EquipmentEx"))
@addMethod(PhotoModePlayerEntityComponent)
private func DescribeNfrPhotoModeNpcPuppet(role: String, puppet: wref<gamePuppet>) -> String {
  if !IsDefined(puppet) { return s"\(role)=undefined"; }
  return s"\(role)Class=\(puppet.GetClassName())"
    + s" \(role)Entity=\(EntityID.GetHash(puppet.GetEntityID()))"
    + s" \(role)Record=\(TDBID.ToStringDEBUG(puppet.GetRecordID()))";
}

/** Stores live preview puppets by native NPC picker slot.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 */
@addField(PlayerPuppet)
private let m_nfrNpcPuppetsBySlot: array<wref<gamePuppet>>;

/** Stores the confirmed slot while its preview puppet is being created.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 */
@addField(PlayerPuppet)
private let m_nfrPendingNpcPickerSlot: Int32;

// Arm a slot only when the picker confirms a character.

/** Arm the association between the confirmed slot and its next preview puppet.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 */
@addMethod(PlayerPuppet)
public final func BeginNfrNpcPickerSlot(slot: Int32) -> Void {
  this.m_nfrPendingNpcPickerSlot = slot + 1;
}
