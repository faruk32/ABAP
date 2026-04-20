@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCANTEEN'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZHIMS_C_CANTEEN
  provider contract transactional_query
  as projection on ZHIMS_I_CANTEEN
  association [1..1] to ZHIMS_I_CANTEEN as _BaseEntity on  $projection.Admid     = _BaseEntity.Admid
                                                       and $projection.Patientid = _BaseEntity.Patientid
{
  key Admid,
  key Patientid,
      Patientname,
      Bedid,
      Ward,
      Food,
      @Consumption: {
        valueHelpDefinition: [ {
          entity.element: 'Currency',
          entity.name: 'I_CurrencyStdVH',
          useForValidation: true
        } ]
      }
      Cukyfield,
      @Semantics: {
        amount.currencyCode: 'Cukyfield'
      }
      Rate,
      Admdate,
      Todate,
      Zdays,
      finalamount,
      @Semantics: {
        user.createdBy: true
      }
      Zcreatedby,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      Zcreatedat,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      Zchangedby,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      Zlcllastchanged,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      Zlastchanged,
      _BaseEntity
}
