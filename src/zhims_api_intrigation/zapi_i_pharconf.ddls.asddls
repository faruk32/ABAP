@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface for Pharmacy Config'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZAPI_I_PHARCONF
    as select from zapi_pharconf
{
    key zuid as Zuid,
    type as Type,
    drugbatch as Drugbatch,
    drugdes as Drugdes,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged
}
