@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Cauti Bundle Order'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZYCAUTI_C_ORDER
  as projection on ZYCAUTI_I_ORDER
{
      @UI.hidden: true
  key Zuuid,
      @UI.hidden: true
  key PatientCode,
      @UI.hidden: true
  key Sid,
      Zdate,
      mainshift,
      MDay,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      MClose,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      MKeep,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      MUnob,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      MMeatal,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      MSecure,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      MReview,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      MAppro,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      MProperly,
      MSig,

      EDay,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      EClose,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      EKeep,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      EUnob,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      EMeatal,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      ESecure,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      EReview,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      EAppro,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      EProperly,
      ESig,

      NDay,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      NClose,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      NKeep,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      NUnob,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      NMeatal,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      NSecure,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      NReview,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      NAppro,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHNG', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      NProperly,
      NSig,
      Zcreatedby,
      Zcreatedat,
      Zchangedby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _bundle : redirected to parent ZYCAUTI_C_BUNDLE
}
