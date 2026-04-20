@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZADMITTED_IN'
@Metadata.ignorePropagatedAnnotations: true

@Metadata.allowExtensions: true
@ObjectModel.resultSet.sizeCategory: #XS

define root view entity ZC_ADMITTED_IN
  provider contract transactional_query as projection on ZI_ADMITTED_IN
{
    key Admittedin
}
