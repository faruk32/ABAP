@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZIPD_PHAR_CON'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZHIMS_C_YIPD_PHAR_CON
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_PHAR_CON
  //  association [1..1] to ZHIMS_I_IPD_PHAR_CON as _BaseEntity on  $projection.Admid     = _BaseEntity.Admid
  //                                                            and $projection.Patientid = _BaseEntity.Patientid
  //                                                            and $projection.Billno    = _BaseEntity.Billno
  //                                                            and $projection.Slno      = _BaseEntity.Slno
{
  key Admid,
  key Patientid,
  key Billno,
  key Slno,
      Billdate,
      Patname,
      Material,
      Matdes,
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
      @Semantics: {
        quantity.unitOfMeasure: 'UnitField'
      }
      Billqty,
      Consumqty,
      Consumtype,
      @UI.hidden: true
      Recvconsumtype,
      Sendby,
      Senddate,
      Sendtime,
      Sendflag,
      //      Recptby,
      //      Recptdate,
      //      Recpttime,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      Zchngdby,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      Zlcllastchanged,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      Zlastchanged
      //      _BaseEntity
}
