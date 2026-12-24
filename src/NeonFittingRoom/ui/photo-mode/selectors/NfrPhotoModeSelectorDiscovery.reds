module NeonFittingRoom

/** Tests whether a row currently exposes an active discrete option selector.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @param None. @return True for a cycleable selector. @errors Missing widgets are skipped. */
@addMethod(PhotoModeMenuListItem)
public func IsNfrDiscreteSelector() -> Bool {
  return IsDefined(this.m_OptionSelector)
    && this.m_OptionSelector.GetRootWidget().IsVisible()
    && ArraySize(this.m_OptionSelectorValues) >= 3;
}

/** Reads selection by native index, including lists with duplicate display labels.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @param None. @return Native option value or -1. @errors Missing options return -1. */
@addMethod(PhotoModeMenuListItem)
public func GetNfrDiscreteSelectorIdentity() -> Int32 {
  let index = this.GetSelectedOptionIndex();
  return index >= 0 && index < ArraySize(this.m_OptionSelectorValues)
    ? this.m_OptionSelectorValues[index].optionData : -1;
}

/** Applies a card through the same selector callbacks used by native arrows and mod wrappers.
 *
 * @dependencies {
 *   "id": "cp2077",
 *   "adopted": "2.51",
 *   "min": "TBD"
 * }
 *
 * @param index Live option index. @param identity Expected option value.
 * @return True when the selection is current. @errors Stale indices are rejected. */
@addMethod(PhotoModeMenuListItem)
public func ApplyNfrDiscreteSelectorOption(index: Int32, identity: Int32) -> Bool {
  if !this.IsNfrDiscreteSelector() || !IsDefined(this.m_photoModeController)
    || index < 0 || index >= ArraySize(this.m_OptionSelectorValues)
    || this.m_OptionSelectorValues[index].optionData != identity {
    return false;
  }
  let data = this.GetData() as PhotoModeMenuListItemData;
  if !IsDefined(data) { return false; }
  let previous = this.GetSelectedOptionIndex();
  if previous == index { return true; }
  this.m_OptionSelector.SetCurrIndex(index);
  this.StartArrowClickedEffect(index < previous ? this.m_LeftArrow : this.m_RightArrow);
  this.m_photoModeController.OnAttributeUpdated(
    data.attributeKey, Cast<Float>(this.GetNfrDiscreteSelectorIdentity())
  );
  return true;
}
