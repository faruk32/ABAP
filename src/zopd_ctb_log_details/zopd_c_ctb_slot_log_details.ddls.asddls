@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for CTB Slots Log Table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZOPD_C_CTB_SLOT_LOG_DETAILS
  //  provider contract transactional_query
  as projection on ZOPD_I_CTB_SLOT_LOG_DETAILS
{
  key Logid,
  key Doctorid,
  key Slno,
  key Bookdate,
  key Slot,
      Telebookingid,
      Patientid,
      Patient,
      Gender,
      Payername,
      Payeruhid,
      Payercat,
      Mob,
      ChangingOperation,
      Zlastchanged,
      Zchangedby,
      Zchangeat,
      /* Associations */
      _parent : redirected to parent ZOPD_C_CTB_LOG_DETAILS
}
