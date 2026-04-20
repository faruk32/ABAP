@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view for OPD Report Delivery Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_OPD_RDEL_item as select from zopd_rdel_item
//  association to parent ZHIMS_I_OPD_RDEL_HDR as _parent on $projection.ZbillNo = _parent.ZbillNo
//                                                    and $projection.Zslno = _parent.Zslno
{
    key zbill_no as ZbillNo,
    key zslno as Zslno,
    zinvestigation as Zinvestigation,
    zdelivered as Zdelivered,
    @Semantics.systemDateTime.createdAt: true
    zdeliv_date as ZdelivDate,
    zdeliv_time as ZdelivTime
//     _parent
}
