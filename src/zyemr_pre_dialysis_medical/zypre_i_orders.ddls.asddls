@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view of Pre Orders'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZYPRE_I_ORDERS
  as select from zypre_orders as orders
  association to parent ZYPRE_I_DIALYSIS as _dialysis on  $projection.Zuuid = _dialysis.Zuuid
                                                      and $projection.AdmId = _dialysis.AdmId
{
  key orders.zuuid      as Zuuid,
  key orders.adm_id     as AdmId,
  key orders.sid        as sid,
      orders.patient_id as PatientId,
      orders.drug_nm    as DrugNm,
      orders.drug_ind   as DrugInd,
      orders.dose       as Dose,
      orders.route      as Route,
      orders.site       as Site,
      orders.freq       as Freq,
      orders.sign       as Sign,
      orders.date2      as Date2,
      orders.time2      as Time2,
      zcreatedby        as Zcreatedby,
      zcreatedat        as Zcreatedat,
      zchangedby        as Zchangedby,
      zlcllastchanged   as Zlcllastchanged,
      zlastchanged      as Zlastchanged,
      _dialysis
}
