@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Surgical Proce item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_SURG_PRO_I as projection on ZHIMS_I_IPD_SURG_PRO_I
{
    key Admid,
    @UI.hidden: true
    key Patientid,
    key Itemno,
    key Sydate,
    @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_SURGERY', entity.element: 'text' }]
    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Surgery,
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged,
    /* Associations */
    _parent: redirected to parent ZHIMS_C_IPD_SURG_HDR
}
