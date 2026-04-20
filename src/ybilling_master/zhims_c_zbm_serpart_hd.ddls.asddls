@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view of service package rate hd'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZBM_SERPART_HD  
provider contract transactional_query
  as projection on ZHIMS_I_ZBM_SERPART_HD
{
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SER_MAT', element: 'MaterialDescription' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    key Serpack,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_RATE', element: 'Rate' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Rate,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_PAYER_RATE_HD', element: 'name' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Payer,
    @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_TPA_COR', entity.element: 'Customer' }]
    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Tpacor,
    @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_EXT_HOS_DOC', entity.element: 'DoctorName' }]
    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Doctor,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_CLINICTYPE', element: 'text' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Clinicty,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_OCCUP_TY', element: 'value_low' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Occuty,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BEDASSIGN', element: 'BedType' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Bedty,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_DEPT_TY', element: 'Dept' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Dept,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCTOR_TY', element: 'text' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Docty,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BOOKING_TY', element: 'text' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Bookty,
    @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ENTITLE_TO', element: 'text' }}]
    @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Entto,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    Zlastchanged,
    _child : redirected to composition child ZHIMS_C_ZBM_SERPART_ITEM
}
