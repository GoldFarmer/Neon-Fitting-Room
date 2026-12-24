module NeonFittingRoom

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
@addField(gameuiPhotoModeMenuController)
private let m_nfrNpcAppearanceAdapter: ref<NfrNativeOptionBrowserAdapter>;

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
@addField(gameuiPhotoModeMenuController)
private let m_nfrNpcBrowserGeneration: Int32;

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
@addField(gameuiPhotoModeMenuController)
private let m_nfrNpcInitialMountPending: Bool;

/** Tracks native NPC selection independently of the optional Clothing preview.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * } */
@addField(gameuiPhotoModeMenuController)
private let m_nfrNpcSelectorTarget: wref<gamePuppet>;

/** Clears NPC-owned presentation state at the start of a reused Photo Mode session.
 * Photo Mode can hide and show this controller without calling `OnUninitialize`, so the prior
 * session's adapters, expanded panels, searches, and puppet references cannot be retained until
 * a fresh NPC selector becomes active.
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
 * @param None. @return None. @errors Partially initialized surfaces are safe. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
public func ResetNfrNpcControlsForPhotoModeShow() -> Void {
  this.m_nfrNpcBrowserGeneration += 1;
  this.m_nfrNpcInitialMountPending = false;
  this.ReleaseNfrNpcOptionBrowsers();
  this.ResetNfrNpcClothingForPhotoModeShow();
}

/**
 * Defers NPC adapter rebuilding until native per-puppet option lists have settled.
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 */
@if(ModuleExists("EquipmentEx"))
private class NfrNpcOptionBrowserRefreshCallback extends DelayCallback {
  private let m_controller: wref<gameuiPhotoModeMenuController>;
  private let m_generation: Int32;
  private let m_remount: Bool;
  private let m_replayClothingAfterSettle: Bool;

  /** Applies the latest NPC selector state. @param None. @return None. @errors Stale callbacks are ignored. */
  public func Call() -> Void {
    if !IsDefined(this.m_controller) { return; }
    this.m_controller.RefreshNfrNpcOptionBrowsers(
      this.m_generation,
      this.m_remount,
      this.m_replayClothingAfterSettle
    );
  }

  /** Creates a deferred refresh. @param controller Owner. @param generation Current generation.
   * @param remount Whether native rows must be rebound.
   * @param replayClothingAfterSettle Whether retained clothing must be replayed after activation.
   * @return Deferred callback. @errors None. */
  public static func Create(
    controller: ref<gameuiPhotoModeMenuController>,
    generation: Int32,
    remount: Bool,
    replayClothingAfterSettle: Bool
  ) -> ref<NfrNpcOptionBrowserRefreshCallback> {
    let callback = new NfrNpcOptionBrowserRefreshCallback();
    callback.m_controller = controller;
    callback.m_generation = generation;
    callback.m_remount = remount;
    callback.m_replayClothingAfterSettle = replayClothingAfterSettle;
    return callback;
  }
}

/** Tracks native NPC selection changes independently for each selected puppet slot.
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
 * @param attribute Changed native attribute. @param option Exact selected option.
 * @return None. @errors Unsupported attributes retain native behavior. */
@if(ModuleExists("EquipmentEx"))
@wrapMethod(gameuiPhotoModeMenuController)
public func OnAttributeOptionSelected(attribute: Uint32, option: PhotoModeOptionSelectorData) -> Void {
  let player: wref<PlayerPuppet>;
  if Equals(attribute, 3433u) {
    // A native Appearance change reconstructs the puppet's component collection. Remove preview
    // items and release every retained component/row reference before the host performs that change.
    this.PrepareNfrNpcClothingForAppearanceChange();
  }
  wrappedMethod(attribute, option);
  if Equals(attribute, 68u) {
    player = this.GetPlayerControlledObject() as PlayerPuppet;
    if IsDefined(player) {
      player.SelectNfrPhotoModeNpcPuppet(option.optionText, option.optionData);
    }
    this.m_nfrNpcInitialMountPending = false;
    this.m_nfrNpcBrowserGeneration += 1;
    this.ScheduleNfrNpcOptionBrowserRefresh(true);
  } else {
    if Equals(attribute, 65u) || Equals(attribute, 57u)
      || Equals(attribute, 56u) || Equals(attribute, 58u) || Equals(attribute, 3433u) {
      this.ScheduleNfrNpcOptionBrowserRefresh(false);
    }
  }
}

/** Mounts the NPC browsers after grid selection enables the populated character selector.
 * Grid selection does not call `OnAttributeOptionSelected`, while native NPC arrow cycling does.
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
 * @param attribute Enabled native attribute. @param enabled Requested state.
 * @return Host result. @errors V's character selector and duplicate requests are ignored. */
@if(ModuleExists("EquipmentEx"))
@wrapMethod(gameuiPhotoModeMenuController)
protected cb func OnSetAttributeOptionEnabled(attribute: Uint32, enabled: Bool) -> Bool {
  let result = wrappedMethod(attribute, enabled);
  let player: wref<PlayerPuppet>;
  let target: wref<gamePuppet>;
  if Equals(attribute, 68u) && !enabled {
    this.m_nfrNpcBrowserGeneration += 1;
    this.m_nfrNpcInitialMountPending = false;
    this.DeactivateNfrNpcClothingBrowser();
    this.ReleaseNfrNpcOptionBrowsers();
    this.EnsureNfrPhotoModeControlsInputGuardFor(this.GetNfrOutfitBrowserHost());
    return result;
  }
  if Equals(attribute, 68u) && enabled {
    player = this.GetPlayerControlledObject() as PlayerPuppet;
    if IsDefined(player) { target = player.GetNfrActivePhotoModeNpcPuppet(); }
  }
  if Equals(attribute, 68u) && enabled
    && !this.m_nfrNpcInitialMountPending
    && IsDefined(target) && NotEquals(target, this.m_nfrNpcSelectorTarget) {
    this.m_nfrNpcInitialMountPending = true;
    this.ScheduleNfrNpcOptionBrowserRefresh(false);
  }
  return result;
}

/** Schedules a per-NPC reread after native dependent selectors update.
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
 * @param remount Whether to replace bindings after a character switch. @return None.
 * @errors A missing game instance prevents scheduling. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func ScheduleNfrNpcOptionBrowserRefresh(remount: Bool) -> Void {
  let delaySystem = GameInstance.GetDelaySystem(this.GetPlayerControlledObject().GetGame());
  delaySystem.DelayCallback(
    NfrNpcOptionBrowserRefreshCallback.Create(
      this, this.m_nfrNpcBrowserGeneration, remount, false
    ),
    0.15,
    false
  );
  // Native character activation can reapply native equipment after the first adapter refresh.
  // Replay retained NFR overrides only after that activation has settled.
  if remount {
    delaySystem.DelayCallback(
      NfrNpcOptionBrowserRefreshCallback.Create(
        this, this.m_nfrNpcBrowserGeneration, false, true
      ),
      0.80,
      false
    );
  }
}

/** Rebinds or refreshes the four selectors belonging to the active NPC.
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
 * @param generation Character-switch generation. @param remount Whether to replace native bindings.
 * @param replayClothingAfterSettle Whether to replay retained clothing after native activation.
 * @return None. @errors Missing native rows are skipped without changing Photo Mode. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
public func RefreshNfrNpcOptionBrowsers(
  generation: Int32,
  remount: Bool,
  replayClothingAfterSettle: Bool
) -> Void {
  if NotEquals(generation, this.m_nfrNpcBrowserGeneration) { return; }
  this.m_nfrNpcInitialMountPending = false;
  if !this.HasNfrActiveNpcSelector() { return; }
  let player = this.GetPlayerControlledObject() as PlayerPuppet;
  if IsDefined(player) { this.m_nfrNpcSelectorTarget = player.GetNfrActivePhotoModeNpcPuppet(); }
  this.EnsureNfrNpcClothingBrowser();
  if replayClothingAfterSettle {
    this.ReplayNfrActiveNpcClothingPreviewState();
  }
  if IsDefined(this.m_nfrNpcAppearanceAdapter) {
    this.EnsureNfrPhotoModeControlsInputGuardFor(this.m_nfrNpcAppearanceAdapter.binding.rowRoot);
  }
  this.ScheduleNfrExpandableScrollRefresh();
}

/** Distinguishes NPC selection from V's attribute-68 selector before mounting NPC-only rows.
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
 * @param None. @return True when the first retained character is not V. @errors Missing rows return false. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func HasNfrActiveNpcSelector() -> Bool {
  let values = this.ReadNfrNativeOptionValues(68u);
  return ArraySize(values) > 0 && NotEquals(StrLower(values[0].optionText), "v");
}

/** Collapses other active-NPC browsers.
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
 * @param exceptID Browser remaining open.
 * @return None. @errors Missing adapters are ignored. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func CollapseNfrNpcOptionBrowserPeers(exceptID: CName) -> Void {
  for adapter in this.m_nfrDiscoveredSelectors {
    this.CollapseNfrNativeTopLevelPeer(adapter, exceptID);
  }
  if NotEquals(exceptID, n"npc_clothing")
    && IsDefined(this.m_nfrNpcClothingControl)
    && this.m_nfrNpcClothingControl.presenter.browser.isExpanded {
    this.ResetNfrClothingGroupSearch(n"npc_clothing");
    this.m_nfrNpcClothingControl.presenter.browser.SetExpanded(false);
  }
}

/**
 * Reapplies active-NPC native geometry.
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
 * @param None. @return None. @errors Missing adapters are skipped.
 */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
public func UpdateNfrNpcOptionBrowserLayouts() -> Void {
  this.UpdateNfrNativeOptionBrowserLayouts();
}

/** Releases bindings owned by the prior active NPC.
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
 * @param None. @return None.
 * @errors Partially initialized adapters are safe. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func ReleaseNfrNpcOptionBrowsers() -> Void {
  this.m_nfrNpcSelectorTarget = null;
  this.m_nfrNpcAppearanceAdapter = null;
}

/** Tears down active-NPC bindings before native rows are destroyed.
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
 * @param None. @return None. @errors Partial initialization is safe. */
@if(ModuleExists("EquipmentEx"))
@wrapMethod(gameuiPhotoModeMenuController)
protected cb func OnUninitialize() -> Void {
  this.m_nfrNpcBrowserGeneration += 1;
  this.m_nfrNpcInitialMountPending = false;
  this.ReleaseNfrNpcOptionBrowsers();
  wrappedMethod();
}
