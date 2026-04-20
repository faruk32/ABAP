@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZYIPD_PHAR_CON_RCV'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZHIMS_C_YIPD_PHAR_CON_RCV
  provider contract transactional_query
  as projection on ZHIMS_I_YIPD_PHAR_CON_RCV

{
  key Admid,
  key Patientid,
  key Billno,
  key Slno,
      Billdate,
      Patname,
      Material,
      Matdes,
      sendflag,
      @Consumption: {
        valueHelpDefinition: [ {
          entity.element: 'Currency',
          entity.name: 'I_CurrencyStdVH',
          useForValidation: true
        } ]
      }
      CukyField,
      @Semantics: {
        amount.currencyCode: 'CukyField'
      }
      Rate,
      @Consumption: {
        valueHelpDefinition: [ {
          entity.element: 'UnitOfMeasure',
          entity.name: 'I_UnitOfMeasureStdVH',
          useForValidation: true
        } ]
      }
      UnitField,
      Consumqty,
      Consumtype,
      Recvconsumqty,
      Recvconsumtype,
      Recptby,
      Recptdate,
      Recpttime,
      Notes,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      Zrcptchngdby,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      Zrcptlcllastchanged,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      Zrcptlastchanged
     
}
where
  sendflag is not initial
