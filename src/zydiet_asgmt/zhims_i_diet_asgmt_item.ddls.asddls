@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for Diet Assignment for Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_DIET_ASGMT_item as select from zdiet_asgmt_item
association to parent ZHIMS_I_DIET_ASGMT as _hdr on $projection.patient_id = _hdr.patient_id
                                                   and $projection.ipd_id = _hdr.ipd_id
//                                                  and $projection.asgmt_id = _hdr.asgmt_id
{
    key patient_id,
    key ipd_id,
    key asgmt_id,
        diet_asgd,
        bkf,
        lunch,
        dinner,
        validf,
        validt,
        _hdr
}
