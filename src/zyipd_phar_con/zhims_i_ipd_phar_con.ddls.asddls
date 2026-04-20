@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZIPD_PHAR_CON'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZHIMS_I_IPD_PHAR_CON
  as select from zyipd_phar_con
{
  key admid           as Admid,
  key patientid       as Patientid,
  key billno          as Billno,
  key slno            as Slno,
      patname         as Patname,
      billdate        as Billdate,
      material        as Material,
      matdes          as Matdes,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_CurrencyStdVH',
        entity.element: 'Currency',
        useForValidation: true
      } ]
      cuky_field      as CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      rate            as Rate,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_UnitOfMeasureStdVH',
        entity.element: 'UnitOfMeasure',
        useForValidation: true
      } ]
      unit_field      as UnitField,
      @Semantics.quantity.unitOfMeasure: 'UnitField'
      billqty         as Billqty,
      consumqty       as Consumqty,
      consumtype      as Consumtype,
      recvconsumtype  as Recvconsumtype,
      sendby          as Sendby,
      senddate        as Senddate,
      sendtime        as Sendtime,
      sendflag        as Sendflag,
      //      recptby         as Recptby,
      //      recptdate       as Recptdate,
      //      recpttime       as Recpttime,
      @Semantics.user.localInstanceLastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged
}
