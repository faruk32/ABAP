@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZAPPLICABILITY'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.resultSet.sizeCategory: #XS

define root view entity ZC_ZAPPLICABILITY
  provider contract transactional_query as projection on ZI_ZAPPLICABILITY
{
    key Applicable
}
