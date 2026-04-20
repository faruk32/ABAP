@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bed Status API ZTF_BED_STATUS_API'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_BED_STATUS_API
  as select distinct from ZTF_BED_STATUS_API as _Bed
  //   inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user
  //                                                and(
  //                                                  (
  //                                                    uloc.Location         = _Bed.location
  //                                                ) )

{
  key _Bed.bedid,
  key _Bed.patientid,
      _Bed.bedtype,
      _Bed.location,
      _Bed.floor,
      _Bed.wardno,
      _Bed.status,
      _Bed.reg_id,
      _Bed.name,
      _Bed.age,
      _Bed.gender,
      _Bed.under_doc

}
where
  location = 'KOLKATA'
