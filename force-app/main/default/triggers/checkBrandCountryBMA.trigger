trigger checkBrandCountryBMA on Brand_Market_Assignment__c (before insert, before update) {
    
    for (Brand_Market_Assignment__c bma : Trigger.new) {
        
        List<KAM_Profile_Country__c> KAMCountry = [SELECT ID FROM KAM_Profile_Country__c WHERE Country__c = :bma.Country__c AND KAM_Profile__c = :bma.KAM_Profile__c];
        List<KAM_Profile_Brand__c> KAMBrand = [SELECT ID FROM KAM_Profile_Brand__c WHERE Brand__c = :bma.Brand__c AND KAM_Profile__c = :bma.KAM_Profile__c];

        if(KAMCountry.size() == 0){
            KAMCountry = [SELECT Country__c FROM KAM_Profile_Country__c WHERE KAM_Profile__c = :bma.KAM_Profile__c];
            
            List<ID> CountryIDs = new List<ID>();
            for (KAM_Profile_Country__c KAMC: KAMCountry){
                CountryIDs.add(KAMC.Country__c);
            }
            
			List<Country__c> Countries = [SELECT Name FROM Country__c WHERE ID IN :CountryIDs];
            List<String> countryNames = new List<String>();
            
            for (Country__c country: Countries){
                countryNames.add(country.Name);
            }
            
            bma.adderror('Country not assigned to KAM. Countries available are: '+countryNames);
        }
        if(KAMBrand.size() == 0){
            KAMBrand = [SELECT Brand__c FROM KAM_Profile_Brand__c WHERE KAM_Profile__c = :bma.KAM_Profile__c];
            
            List<ID> BrandIDs = new List<ID>();
            for (KAM_Profile_Brand__c KAMC: KAMBrand){
                BrandIDs.add(KAMC.Brand__c);
            }
            
			List<Brand__c> brands = [SELECT Name FROM Brand__c WHERE ID IN :BrandIDs];
            List<String> brandNames = new List<String>();
            
            for (Brand__c brand: brands){
                brandNames.add(brand.Name);
            }
            
            bma.adderror('Brand not assigned to KAM. Brands available are: '+brandNames);
        }
        
        Country__c countryName = [SELECT Name FROM Country__c WHERE ID=:bma.Country__c ];
        Brand__c brandName = [SELECT Name FROM Brand__c WHERE ID =: bma.Brand__c];
        KAM_Profile__c KAMNumber = [SELECT Name FROM KAM_Profile__c WHERE ID =: bma.KAM_Profile__c];
        
        bma.Brand_Market_Assignment_Name__c = KAMNumber.Name+' '+brandName.Name+' '+countryName.Name;
    }
}