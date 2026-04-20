@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZYIPD_PHAR_CON_RCV'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZHIMS_I_YIPD_PHAR_CON_RCV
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
      
      sendflag,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_CurrencyStdVH',
        entity.element: 'Currency',
        useForValidation: true
      } ]
      cuky_field          as CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      rate                as Rate,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_UnitOfMeasureStdVH',
        entity.element: 'UnitOfMeasure',
        useForValidation: true
      } ]
      unit_field          as UnitField,
      consumqty           as Consumqty,
      consumtype          as Consumtype,
      recvconsumqty       as Recvconsumqty,
      recvconsumtype      as Recvconsumtype,
      recptby             as Recptby,
      recptdate           as Recptdate,
      recpttime           as Recpttime,
      notes               as Notes,
      @Semantics.user.localInstanceLastChangedBy: true
      zrcptchngdby        as Zrcptchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zrcptlcllastchanged as Zrcptlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zrcptlastchanged    as Zrcptlastchanged
}
