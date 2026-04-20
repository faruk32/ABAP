@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View For Alloted Bed'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define root view entity ZI_ALLOTEDBED
  as select from zallotedbed_ty
  //composition of target_data_source_name as _association_name
{
      @UI.lineItem: [{ position: 10, label: 'Allocated Bed' }]
      @ObjectModel.text.element: [ 'cbed_type' ]
  key allocbed as Allocbed,
      @UI.lineItem: [{ position: 10, label: 'Chargeable Bed Type' }]
      @EndUserText.label: 'Chargeable Bed Type'
      cbed_type
      //    _association_name // Make association public
}
