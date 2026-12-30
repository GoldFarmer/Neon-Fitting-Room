module NeonFittingRoom

/** Track the NPC picker slot and release outgoing row bindings before native picker navigation.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param elementIndex Grid position. @param buttonData Native grid option.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@wrapMethod(PhotoModeMenuListItem)
public final func GridElementAction(elementIndex: Int32, buttonData: Int32) -> Void {
  let data = this.GetData() as PhotoModeMenuListItemData;
  let attribute = IsDefined(data) ? data.attributeKey : 0u;
  let isNpcPicker = attribute == 55u || attribute == 63u;
  if isNpcPicker && IsDefined(this.m_photoModeController) {
    this.m_photoModeController.SuspendNfrNpcOverlay();
  }
  if attribute == 55u && IsDefined(this.m_photoModeController) {
    this.m_photoModeController.RememberNfrNpcPickerSlot(elementIndex);
  }
  if attribute == 63u && IsDefined(this.m_photoModeController) {
    this.m_photoModeController.NoteNfrNpcPickerSlot(this.m_photoModeController.m_nfrRequestedPickerSlot);
  }
  wrappedMethod(elementIndex, buttonData);
}

// Close card panels before a native tab change.

/** Close expanded card panels before the native page changes.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param page Requested page.
 * @return Native callback result. @errors Unavailable controls are skipped by NFR.
 */
@wrapMethod(gameuiPhotoModeMenuController)
protected cb func OnSetCurrentMenuPage(page: Uint32) -> Bool {
  if this.m_currentPage != page {
    this.CloseNfrNpcPanelsForTabExit();
  }
  return wrappedMethod(page);
}

/** Release NPC row disclosures before picker navigation.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param None.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
public final func SuspendNfrNpcOverlay() -> Void {
  this.m_nfrNpcAppearanceAdapter = null;
  let index = ArraySize(this.m_nfrDiscoveredSelectors) - 1;
  while index >= 0 {
    let adapter = this.m_nfrDiscoveredSelectors[index];
    if IsDefined(adapter) && IsDefined(adapter.binding) && IsDefined(adapter.binding.overlayParent)
      && adapter.binding.attribute >= 54u {
      ArrayErase(this.m_nfrDiscoveredSelectors, index);
      this.ReleaseNfrDiscoveredSelector(adapter);
    }
    index -= 1;
  }
}

/** Release NPC row disclosures before picker navigation.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param None.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@if(!ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
public final func SuspendNfrNpcOverlay() -> Void {}

/** Bind or refresh the disclosure using the live row supplied by native selector setup.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param values Published native options. @param startData Initial option identity.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@if(ModuleExists("EquipmentEx"))
@wrapMethod(PhotoModeMenuListItem)
public final func SetupOptionSelector(
  values: script_ref<array<PhotoModeOptionSelectorData>>,
  startData: Int32
) -> Void {
  wrappedMethod(values, startData);
  let owner = this.m_photoModeController;
  if IsDefined(owner) {
    owner.BindNfrDisclosureFromRow(this, Deref(values));
  }
}

// Bind the native receiver directly while its setup callback owns the row.

/** Attach an eligible row disclosure or refresh its expanded cards.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param row Live native selector. @param options Published options.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
public final func BindNfrDisclosureFromRow(
  row: wref<PhotoModeMenuListItem>,
  options: array<PhotoModeOptionSelectorData>
) -> Void {

  let data = row.GetData() as PhotoModeMenuListItemData;
  let root = row.GetRootWidget();
  if !IsDefined(data) || !IsDefined(root) || this.IsNfrDedicatedSelector(root) { return; }
  let adapter = this.FindNfrDiscoveredSelector(root);
  if IsDefined(adapter) {
    if adapter.binding.presenter.browser.isExpanded {
      this.RefreshNfrDiscoveredSelectorCards(adapter, row);
    }
    if data.attributeKey == 3433u && this.m_currentPage == 3u {
      this.m_nfrNpcAppearanceAdapter = adapter;
      this.ScheduleNfrNpcOptionBrowserRefresh(false);
    }
    return;
  }
  if !row.IsNfrDiscreteSelector() { return; }
  let attribute = data.attributeKey;
  let id = StringToName(s"discovered_\(attribute)");
  adapter = this.AttachNfrNativeOptionSiblingBrowser(
    attribute, id, options, id, n"nfrDiscoveredDisclosure", n"OnNfrDiscoveredSelectorToggle", row
  );
  if IsDefined(adapter) {
    ArrayPush(this.m_nfrDiscoveredSelectors, adapter);
    if attribute == 3433u {
      this.m_nfrNpcAppearanceAdapter = adapter;
      if this.m_currentPage == 3u {
        this.ScheduleNfrNpcOptionBrowserRefresh(false);
      }
    }
  }
}

/** Remove expanded card panels while retaining their row disclosures.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param None.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func CloseNfrNpcPanelsForTabExit() -> Void {
  for adapter in this.m_nfrDiscoveredSelectors {
    if IsDefined(adapter.binding.overlayParent) && IsDefined(adapter.binding.presenter.browser.host) {
      adapter.binding.presenter.browser.SetExpanded(false);
      this.RemoveNfrClickedNpcPanel(adapter);
    }
  }
}

/** Remove expanded card panels while retaining their row disclosures.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param None.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@if(!ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func CloseNfrNpcPanelsForTabExit() -> Void {}

/** Restore title spacing after the native row resets its orientation.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param isReversed Native row orientation.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@if(ModuleExists("EquipmentEx"))
@wrapMethod(PhotoModeMenuListItem)
public final func SetReversedUI(isReversed: Bool) -> Void {
  wrappedMethod(isReversed);
  let owner = this.m_photoModeController;
  if IsDefined(owner) {
    owner.RestoreNfrNativeDisclosureTitle(inkWidgetRef.Get(this.m_TextRootWidgetRef), this.GetRootWidget());
  }
}

/** Reserve space for the disclosure after the native title layout is reset.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param title Native title widget. @param root Native row widget.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
public final func RestoreNfrNativeDisclosureTitle(title: wref<inkWidget>, root: wref<inkWidget>) -> Void {
  let adapter = this.FindNfrDiscoveredSelector(root);
  if !IsDefined(title) || !IsDefined(adapter) || !IsDefined(adapter.binding.overlayParent) { return; }
  let margin = title.GetMargin();
  adapter.binding.labelMargin = margin;
  title.SetMargin(new inkMargin(margin.left + 62.0, margin.top, margin.right, margin.bottom));
}

/** Retry NPC Look at Camera binding after the row becomes enabled.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param enabled Native enabled state.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@if(ModuleExists("EquipmentEx"))
@wrapMethod(PhotoModeMenuListItem)
public final func SetIsEnabled(enabled: Bool) -> Void {
  wrappedMethod(enabled);
  let owner = this.m_photoModeController;
  if !enabled || !IsDefined(owner) { return; }
  let data = this.GetData() as PhotoModeMenuListItemData;
  if !IsDefined(data) { return; }
  if data.attributeKey == 58u && ArraySize(this.m_OptionSelectorValues) >= 3 {
    owner.BindNfrDisclosureFromRow(this, this.m_OptionSelectorValues);
  }
}

/** Associate the confirmed picker slot with the next registered NPC puppet.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * @param slot Confirmed NPC picker slot.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@addMethod(gameuiPhotoModeMenuController)
public final func NoteNfrNpcPickerSlot(slot: Int32) -> Void {
  let player = this.GetPlayerControlledObject() as PlayerPuppet;
  if IsDefined(player) { player.BeginNfrNpcPickerSlot(slot); }
}

/** Stores the NPC slot selected before opening the picker.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 */
@addField(gameuiPhotoModeMenuController)
public let m_nfrRequestedPickerSlot: Int32;

/** Record the NPC slot opened by the picker.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 * @param slot Opened NPC picker slot.
 * @return None. @errors Unavailable controls are skipped by NFR.
 */
@addMethod(gameuiPhotoModeMenuController)
public final func RememberNfrNpcPickerSlot(slot: Int32) -> Void {
  this.m_nfrRequestedPickerSlot = slot;
}