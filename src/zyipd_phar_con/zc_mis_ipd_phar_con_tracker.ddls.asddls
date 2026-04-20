@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'MIS FOR IPD CONSUMABLE TRACKER'
}
@ObjectModel: {
  usageType.dataClass: #MIXED, 
  usageType.serviceQuality: #X, 
  usageType.sizeCategory: #S
}
define view entity ZC_MIS_IPD_PHAR_CON_TRACKER
  as select from ZMIS_IPD_PHAR_CON_TRACKER
  association [1..1] to ZMIS_IPD_PHAR_CON_TRACKER as _BaseEntity on $projection.Admid = _BaseEntity.Admid and $projection.Patientid = _BaseEntity.Patientid and $projection.Billno = _BaseEntity.Billno and $projection.Slno = _BaseEntity.Slno
{
  @EndUserText: {
    label: 'Admission Id', 
    quickInfo: 'Admission Id'
  }
  key Admid,
  @EndUserText: {
    label: 'Admission Id', 
    quickInfo: 'Admission Id'
  }
  key Patientid,
  @EndUserText: {
    label: 'Admission Id', 
    quickInfo: 'Admission Id'
  }
  key Billno,
  @EndUserText: {
    label: 'Admission Id', 
    quickInfo: 'Admission Id'
  }
  key Slno,
  @EndUserText: {
    label: 'Date', 
    quickInfo: 'date'
  }
  Billdate,
  Patname,
  @EndUserText: {
    label: 'Material', 
    quickInfo: 'Material Number'
  }
  Material,
  @EndUserText: {
    label: 'Material Description', 
    quickInfo: 'Material Description'
  }
  Matdes,
  CukyField,
  @EndUserText: {
    label: 'Amount', 
    quickInfo: 'Amount'
  }
  @Semantics: {
    amount.currencyCode: 'CukyField'
  }
  Rate,
  UnitField,
  @EndUserText: {
    label: 'Quanty', 
    quickInfo: 'Quanty'
  }
  @Semantics: {
    quantity.unitOfMeasure: 'UnitField'
  }
  Billqty,
  Consumqty,
  @EndUserText: {
    label: 'Consumable Type', 
    quickInfo: 'Consumable Type'
  }
  Consumtype,
  @EndUserText: {
    label: 'User ID', 
    quickInfo: 'USER ID'
  }
  Sendby,
  @EndUserText: {
    label: 'Date', 
    quickInfo: 'date'
  }
  Senddate,
  @EndUserText: {
    label: 'Time', 
    quickInfo: 'Time'
  }
  Sendtime,
  @EndUserText: {
    label: 'Truth Value', 
    quickInfo: 'Truth Value: True/False'
  }
  Sendflag,
  @EndUserText: {
    label: 'User ID', 
    quickInfo: 'USER ID'
  }
  Recptby,
  @EndUserText: {
    label: 'Date', 
    quickInfo: 'date'
  }
  Recptdate,
  @EndUserText: {
    label: 'Time', 
    quickInfo: 'Time'
  }
  Recpttime,
  Recvconsumqty,
  @EndUserText: {
    label: 'Consumable Type', 
    quickInfo: 'Consumable Type'
  }
  Recvconsumtype,
  Notes
//  @EndUserText: {
//    label: 'Created By', 
//    quickInfo: 'Created By User'
//  }
//  Zcreatedby,
//  @EndUserText: {
//    label: 'Created On', 
//    quickInfo: 'Creation Date Time'
//  }
//  Zcreatedat,
//  @EndUserText: {
//    label: 'Changed By', 
//    quickInfo: 'Local Instance Last Changed By User'
//  }
//  Zchngdby,
//  @EndUserText: {
//    label: 'Changed On', 
//    quickInfo: 'Local Instance Last Change Date Time'
//  }
//  Zlcllastchanged,
//  @EndUserText: {
//    label: 'Changed On', 
//    quickInfo: 'Last Change Date Time'
//  }
//  Zlastchanged,
//  @EndUserText: {
//    label: 'Changed By', 
//    quickInfo: 'Local Instance Last Changed By User'
//  }
//  Zrcptchngdby,
//  @EndUserText: {
//    label: 'Changed On', 
//    quickInfo: 'Local Instance Last Change Date Time'
//  }
//  Zrcptlcllastchanged,
//  @EndUserText: {
//    label: 'Changed On', 
//    quickInfo: 'Last Change Date Time'
//  }
//  Zrcptlastchanged,
//  _BaseEntity
}
