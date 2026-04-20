@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for Diet Assignment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define root view entity ZHIMS_I_DIET_ASGMT as select from zdiet_asgmt_hdr
composition [1..*] of ZHIMS_I_DIET_ASGMT_item as _item
{
    key patient_id,
    key ipd_id,
 //   key asgmt_id,
        diag,
        remark,
       @Search.defaultSearchElement: true
        _item
}
