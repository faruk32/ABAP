@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Cardiology Thoracic Medicine'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZOPD_i_CARD_THORA_MEDICINE as select from zopd_card_th_med
//composition of target_data_source_name as _association_name
  association to parent ZOPD_i_CARDIO_thoracic as _medi on  $projection.zuuid   = _medi.Zuuid
                                                   and $projection.opd_bill = _medi.OpdBill
                                                   
                                                   
                                                   
{
  key zuuid,
  key opd_bill,
  key slno,
      fetchm,
      medcinname,
      productstatus,
      route,
      dosage,
      value,
      duration,
      zwhen,
      note,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      //    _association_name // Make association public
      _medi
}
