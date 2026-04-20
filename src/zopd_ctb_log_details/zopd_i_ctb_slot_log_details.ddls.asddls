@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic  View for CTB Slots Log Table'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZOPD_I_CTB_SLOT_LOG_DETAILS
  as select from zopd_ctbslot_log
  association to parent ZOPD_I_CTB_LOG_DETAILS as _parent on  $projection.Doctorid = _parent.Doctorid
                                                   and $projection.Bookdate = _parent.Zbookdate
                                                   and $projection.Logid = _parent.Logid
{
  key logid              as Logid,
  key doctorid           as Doctorid,
  key slno               as Slno,
  key bookdate           as Bookdate,
  key slot               as Slot,
      telebookingid      as Telebookingid,
      patientid          as Patientid,
      patient            as Patient,
      gender             as Gender,
      payername          as Payername,
      payeruhid          as Payeruhid,
      payercat           as Payercat,
      mob                as Mob,
      changing_operation as ChangingOperation,
      zlastchanged       as Zlastchanged,
      zchangedby         as Zchangedby,
      zchangeat          as Zchangeat,
      _parent
}
