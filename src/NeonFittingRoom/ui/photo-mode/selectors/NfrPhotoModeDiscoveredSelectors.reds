module NeonFittingRoom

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
  let source = evt.GetTarget();
  let binding: ref<NfrPhotoModeNativeSelectorBinding>;
  let row: wref<PhotoModeMenuListItem>;
  for adapter in this.m_nfrDiscoveredSelectors {
    binding = adapter.binding;
    if Equals(target, binding.titleHit) || Equals(target, binding.optionHit)
      || Equals(target, binding.presenter.browser.disclosure)
      || Equals(source, binding.presenter.browser.disclosure) {
      row = this.GetMenuItem(binding.attribute);
      if !IsDefined(row) || !row.IsNfrDiscreteSelector() || !binding.rowRoot.IsVisible() {
        return false;
      }
      if IsDefined(binding.overlayParent) && !binding.presenter.browser.isExpanded {
        if !Equals(row.GetRootWidget(), binding.rowRoot) { return false; }
        if !binding.presenter.browser.AttachSiblingHost(n"nfrNpcClickedCardPanel") { return false; }
      }
      if !binding.presenter.browser.isExpanded {
        this.UpdateNfrNativeOptionAdapterItems(adapter, this.ReadNfrNativeOptionValues(binding.attribute));
      }
      let toggled = this.ToggleNfrNativeOptionBrowser(evt, adapter, n"OnNfrDiscoveredSelectorCard");
      binding.presenter.SetActiveIdentity(row.GetNfrDiscreteSelectorIdentity());
      this.UpdateNfrNativeOptionCardVisuals(adapter);
      if IsDefined(binding.overlayParent) && !binding.presenter.browser.isExpanded {
        this.RemoveNfrClickedNpcPanel(adapter);
      }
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

/** Remove the click-created panel and release its card and search callbacks.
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
 */
@if(ModuleExists("EquipmentEx"))
@addMethod(gameuiPhotoModeMenuController)
private func RemoveNfrClickedNpcPanel(adapter: ref<NfrNativeOptionBrowserAdapter>) -> Void {
  let browser = adapter.binding.presenter.browser;
  let host = browser.host;
  if !IsDefined(host) { return; }
  this.ReleaseNfrCardSearch(browser);
  for card in browser.cards {
    card.UnregisterFromCallback(n"OnRelease", this, n"OnNfrDiscoveredSelectorCard");
  }
  browser.cardBuildGeneration += 1;
  ArrayClear(browser.cards);
  browser.surface = null;
  browser.host = null;
  let parent = host.GetParentWidget() as inkCompoundWidget;
  if IsDefined(parent) { parent.RemoveChild(host); }
}
