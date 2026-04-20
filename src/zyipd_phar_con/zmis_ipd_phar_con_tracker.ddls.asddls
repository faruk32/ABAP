@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS FOR IPD CONSUMABLE TRACKER'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMIS_IPD_PHAR_CON_TRACKER
  as select from zyipd_phar_con
{
  key admid               as Admid,
  key patientid           as Patientid,
  key billno              as Billno,
  key slno                as Slno,
      billdate            as Billdate,
      patname             as Patname,
      material            as Material,
      matdes              as Matdes,
      cuky_field          as CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      rate                as Rate,
      unit_field          as UnitField,
      @Semantics.quantity.unitOfMeasure: 'UnitField'
      billqty             as Billqty,
      consumqty           as Consumqty,
      consumtype          as Consumtype,
      sendby              as Sendby,
      senddate            as Senddate,
      sendtime            as Sendtime,
      sendflag            as Sendflag,
      recptby             as Recptby,
      recptdate           as Recptdate,
      recpttime           as Recpttime,
      recvconsumqty       as Recvconsumqty,
      recvconsumtype      as Recvconsumtype,
      notes               as Notes
//      zcreatedby          as Zcreatedby,
//      zcreatedat          as Zcreatedat,
//      zchngdby            as Zchngdby,
//      zlcllastchanged     as Zlcllastchanged,
//      zlastchanged        as Zlastchanged,
//      zrcptchngdby        as Zrcptchngdby,
//      zrcptlcllastchanged as Zrcptlcllastchanged,
//      zrcptlastchanged    as Zrcptlastchanged
}
