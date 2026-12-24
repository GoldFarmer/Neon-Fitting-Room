module NeonFittingRoom

/** Gates discovery until the menu has completed its native show callback.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * } */
@addField(gameuiPhotoModeMenuController)
private let m_nfrDiscoveryReady: Bool;

/** Holds the last observed and applied active-tab states for the menu update callback. */
private class NfrSelectorSnapshot extends IScriptable {
  public let elapsed: Float;
  public let observed: String;
  public let applied: String;
  public let observedRows: array<wref<inkWidget>>;
  public let appliedRows: array<wref<inkWidget>>;

  /** Compares ordered mounted widget identities.
   * @param a First list. @param b Second list. @return Whether equal. @errors None. */
  public static func SameRows(a: array<wref<inkWidget>>, b: array<wref<inkWidget>>) -> Bool {
    if ArraySize(a) != ArraySize(b) { return false; }
    let index: Int32;
    while index < ArraySize(a) {
      if NotEquals(a[index], b[index]) { return false; }
      index += 1;
    }
    return true;
  }
}

/** Stores reconciliation state owned by the Photo Mode menu update callback.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * } */
@addField(gameuiPhotoModeMenuController)
private let m_nfrSelectorSnapshot: ref<NfrSelectorSnapshot>;

/** Samples eligible rows after native updates and reconciles stable changes once.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param timeDelta Elapsed update time. @return Native result. @errors Missing lists are skipped. */
@if(ModuleExists("EquipmentEx"))
@wrapMethod(gameuiPhotoModeMenuController)
protected cb func OnUpdate(timeDelta: Float) -> Bool {
  let result = wrappedMethod(timeDelta);
  let state = this.m_nfrSelectorSnapshot;
  if !this.m_nfrDiscoveryReady || !IsDefined(state) { return result; }
  state.elapsed += timeDelta;
  if state.elapsed < 0.25 { return result; }
  state.elapsed = 0.0;
  let page = this.m_currentPage;
  let controller = this.GetMenuPage(page);
  if !IsDefined(controller) || !IsDefined(controller.GetList()) { return result; }
  let list = controller.GetList();
  let snapshot = s"page=\(page)";
  let rows: array<wref<inkWidget>>;
  let index: Int32;
  while index < list.Size() {
    let widget = list.GetItemAt(index);
    if IsDefined(widget) && widget.IsVisible() {
      let row = widget.GetControllerByType(n"PhotoModeMenuListItem") as PhotoModeMenuListItem;
      if IsDefined(row) && row.IsNfrDiscreteSelector() {
        let data = row.GetData() as PhotoModeMenuListItemData;
        if IsDefined(data) {
          ArrayPush(rows, widget);
          let count = row.GetNfrOptionSelectorCount();
          snapshot += s"|\(data.attributeKey):\(count)";
          let i: Int32 = 0;
          while i < count {
            let option = row.GetNfrOptionSelectorValue(i);
            snapshot += s":\(option.optionData):\(StrLen(option.optionText)):\(option.optionText)";
            i += 1;
          }
        }
      }
    }
    index += 1;
  }
  if NotEquals(snapshot, state.observed) || !NfrSelectorSnapshot.SameRows(rows, state.observedRows) {
    state.observed = snapshot;
    state.observedRows = rows;
    return result;
  }
  if Equals(snapshot, state.applied) && NfrSelectorSnapshot.SameRows(rows, state.appliedRows) {
    return result;
  }
  state.applied = snapshot;
  state.appliedRows = rows;
  this.RefreshNfrDiscoveredSelectorSupport();
  return result;
}

/** Discovers eligible rows through the existing native card integration.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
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
@addMethod(gameuiPhotoModeMenuController)
private func RefreshNfrDiscoveredSelectorSupport() -> Void {
  this.RefreshNfrDiscoveredSelectors(this.m_currentPage);
  if IsDefined(this.m_nfrNpcAppearanceAdapter) && this.HasNfrActiveNpcSelector() {
    this.EnsureNfrNpcClothingBrowser();
  }
}

/** Safely disables discovery when native card support is unavailable.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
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
@if(!ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func RefreshNfrDiscoveredSelectorSupport() -> Void {}

/** Retains discovered selectors for the active page.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 * */
@if(ModuleExists("EquipmentEx"))
@addField(gameuiPhotoModeMenuController)
private let m_nfrDiscoveredSelectors: array<ref<NfrNativeOptionBrowserAdapter>>;

/** Reconciles mounted discrete selectors after native page and option updates.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param page Active page. @return None. @errors Unavailable rows are skipped. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
public func RefreshNfrDiscoveredSelectors(page: Uint32) -> Void {
  let controller = this.GetMenuPage(page);
  if !IsDefined(controller) { return; }
  let list = controller.GetList();
  if !IsDefined(list) { return; }
  let widget: wref<inkWidget>;
  let row: wref<PhotoModeMenuListItem>;
  let data: ref<PhotoModeMenuListItemData>;
  let adapter: ref<NfrNativeOptionBrowserAdapter>;
  let options: array<PhotoModeOptionSelectorData>;
  let present: array<ref<NfrNativeOptionBrowserAdapter>>;
  let rows: array<wref<PhotoModeMenuListItem>>;
  let id: CName;
  let index: Int32;
  while index < list.Size() {
    widget = list.GetItemAt(index);
    index += 1;
    if !IsDefined(widget) || !widget.IsVisible() {
      row = null;
    } else {
      row = widget.GetControllerByType(n"PhotoModeMenuListItem") as PhotoModeMenuListItem;
    }
    if IsDefined(row) && row.IsNfrDiscreteSelector() { ArrayPush(rows, row); }
  }
  for row in rows {
    if IsDefined(row) {
      widget = row.GetRootWidget();
      if IsDefined(widget) && widget.IsVisible() && !this.IsNfrDedicatedSelector(widget) {
      data = row.GetData() as PhotoModeMenuListItemData;
      if IsDefined(data) && Equals(row, this.GetMenuItem(data.attributeKey)) {
        adapter = this.FindNfrDiscoveredSelector(widget);
        if !IsDefined(adapter) {
          id = StringToName(s"discovered_\(page)_\(data.attributeKey)");
          options = this.ReadNfrNativeOptionValues(data.attributeKey);
          adapter = this.AttachNfrNativeOptionSiblingBrowser(
            data.attributeKey, id, options, id, n"nfrDiscoveredDisclosure",
            n"OnNfrDiscoveredSelectorToggle"
          );
        } else if adapter.binding.presenter.browser.isExpanded {
          this.RefreshNfrDiscoveredSelectorCards(adapter, row);
        }
        if IsDefined(adapter) {
          this.UpdateNfrNativeOptionBrowserLayout(adapter);
          ArrayPush(present, adapter);
        }
      }
    }
  }
  }
  for adapter in this.m_nfrDiscoveredSelectors {
    if !ArrayContains(present, adapter) {
      this.ReleaseNfrDiscoveredSelector(adapter);
    }
  }
  this.m_nfrDiscoveredSelectors = present;
  // NPC Clothing borrows the Appearance row's layout; discovery still owns its card adapter.
  this.m_nfrNpcAppearanceAdapter = null;
  for adapter in present {
    if adapter.binding.attribute == 3433u { this.m_nfrNpcAppearanceAdapter = adapter; }
  }
}

/** Detects rows already bound by specialized NFR adapters.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param widget Native row. @return Whether NFR already owns its card behavior. @errors None. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func IsNfrDedicatedSelector(widget: wref<inkWidget>) -> Bool {
  return IsDefined(this.m_nfrOutfitNativeMenuItem)
    && Equals(this.m_nfrOutfitNativeMenuItem.GetRootWidget(), widget);
}

/** Finds the adapter by the actual mounted widget.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param widget Native row widget. @return Adapter or null. @errors None. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func FindNfrDiscoveredSelector(widget: wref<inkWidget>) -> ref<NfrNativeOptionBrowserAdapter> {
  for adapter in this.m_nfrDiscoveredSelectors {
    if Equals(adapter.binding.rowRoot, widget) { return adapter; }
  }
  return null;
}

/** Updates expanded cards only when native option identities or labels change.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param adapter Mounted browser. @param row Live selector. @return None. @errors None. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func RefreshNfrDiscoveredSelectorCards(
  adapter: ref<NfrNativeOptionBrowserAdapter>,
  row: wref<PhotoModeMenuListItem>
) -> Void {
  let model = adapter.binding.presenter.model;
  let count = row.GetNfrOptionSelectorCount();
  let changed = count != ArraySize(model.items);
  let index: Int32;
  let option: PhotoModeOptionSelectorData;
  while !changed && index < count {
    option = row.GetNfrOptionSelectorValue(index);
    changed = option.optionData != model.items[index].identity
      || NotEquals(option.optionText, model.items[index].label);
    index += 1;
  }
  if changed {
    this.UpdateNfrNativeOptionAdapterItems(adapter, this.ReadNfrNativeOptionValues(adapter.binding.attribute));
    this.RebuildNfrNativeOptionCards(adapter, n"OnNfrDiscoveredSelectorCard");
    this.ScheduleNfrExpandableScrollRefresh();
  }
  adapter.binding.presenter.SetActiveIdentity(row.GetNfrDiscreteSelectorIdentity());
  this.UpdateNfrNativeOptionCardVisuals(adapter);
}

/** Routes discovery disclosure clicks to the shared native adapter.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param evt Pointer release. @return Whether a browser toggled. @errors Unknown targets are skipped. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
protected cb func OnNfrDiscoveredSelectorToggle(evt: ref<inkPointerEvent>) -> Bool {
  if !IsDefined(evt) || !evt.IsAction(n"click") { return false; }
  let target = evt.GetCurrentTarget();
  let binding: ref<NfrPhotoModeNativeSelectorBinding>;
  let row: wref<PhotoModeMenuListItem>;
  for adapter in this.m_nfrDiscoveredSelectors {
    binding = adapter.binding;
    if Equals(target, binding.titleHit) || Equals(target, binding.optionHit)
      || Equals(target, binding.presenter.browser.disclosure) {
      row = this.GetMenuItem(binding.attribute);
      if !IsDefined(row) || !row.IsNfrDiscreteSelector() || !binding.rowRoot.IsVisible() {
        return false;
      }
      if !binding.presenter.browser.isExpanded {
        this.UpdateNfrNativeOptionAdapterItems(adapter, this.ReadNfrNativeOptionValues(binding.attribute));
      }
      let toggled = this.ToggleNfrNativeOptionBrowser(evt, adapter, n"OnNfrDiscoveredSelectorCard");
      binding.presenter.SetActiveIdentity(row.GetNfrDiscreteSelectorIdentity());
      this.UpdateNfrNativeOptionCardVisuals(adapter);
      return toggled;
    }
  }
  return false;
}

/** Applies discovered cards through the native option callback path.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param evt Pointer release. @return Whether an option was selected. @errors Invalid targets are skipped. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
protected cb func OnNfrDiscoveredSelectorCard(evt: ref<inkPointerEvent>) -> Bool {
  for adapter in this.m_nfrDiscoveredSelectors {
    if adapter.binding.presenter.browser.isExpanded && this.SelectNfrNativeOptionCard(evt, adapter) {
      return true;
    }
  }
  return false;
}

/** Cancels queued discovery before the native widget tree is destroyed.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @param None. @return None. @errors None. */
@wrapMethod(gameuiPhotoModeMenuController)
protected cb func OnUninitialize() -> Void {
  this.m_nfrDiscoveryReady = false;
  this.m_nfrSelectorSnapshot = null;
  wrappedMethod();
}

/** Removes a discovered adapter from a previous page or inactive row.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @dependencies {
 *   "id": "equipmentEx",
 *   "adopted": "1.2.9",
 *   "min": "TBD"
 * }
 *
 * @param adapter Bound selector. @return None. @errors Missing widgets are ignored. */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func ReleaseNfrDiscoveredSelector(adapter: ref<NfrNativeOptionBrowserAdapter>) -> Void {
  this.ReleaseNfrNativeOptionBrowser(adapter, n"OnNfrDiscoveredSelectorToggle", n"OnNfrDiscoveredSelectorCard");
}
