@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumtion CDS for User Location'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZC_Userlocation
  as select from ZUSER_I_LOCATION
  
{
  key UserId,
      Location,

      concat( 'CB', UserId ) as user_cb,
      case Location when 'KOLKATA' then 'KL01'
       when 'SILIGURI' then 'SL01'
      else '' end            as Loc
}
