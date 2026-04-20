@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help: Bank Details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_BANKDETAILS as select from I_Bank_2
{
    key BankCountry,
    @EndUserText.label: 'Bank Id'
    key BankInternalID,
    @EndUserText.label: 'Bank Name'
    BankName,
    Region,
    StreetName,
    ShortStreetName,
    CityName,
    ShortCityName,
    SWIFTCode,
    BankNetworkGrouping,
    IsPostBankAccount,
    IsMarkedForDeletion,
    Bank,
    PostOfficeBankAccount,
    Branch,
    BankBranch,
    CheckDigitCalculationMethod,
    BankDataFileFormat,
    AddressID,
    BankCategory,
    /* Associations */
    _Address,
    _BankAdditionalFields,
    _BankAddress,
    _Country,
    _HouseBank,
    _IntradayRule,
    _Region
} 
