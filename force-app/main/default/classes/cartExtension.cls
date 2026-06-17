public class cartExtension 
{
    public Cart__c c{get; set;}
    public Id recordId {get; set;}
    public List<Item__c> activeItems {get;set;}
    public Brand__c[] brands {get;set;}    
    public Country__c[] countries {get;set;}
    public SelectOption[] brandValueList { get; set; }
    public String[] brandValues { get; set; }
    public SelectOption[] countryValueList { get; set; }
    public String[] countryValues { get; set; }
    
    
    public cartExtension(apexpages.standardcontroller stdCon)
    {
        this.recordId = stdCon.getId();
        if(recordId!=null)
        {
            this.c=[SELECT id,kam__c, kam__r.name, shipping_address__c,customer__c, customer__r.Name, customer__r.Brand_Name__c, customer__r.Country__c, customer__r.MailingAddress, customer__r.otheraddress  FROM Cart__c where Id =:recordId];
            activeItems =(List<Item__c> )selectListByName('Item__c', 'where Active__c=true');
            brandValuelist=getBrandSelections();
            countryValuelist=getCountrySelections();
            if(c.customer__r.Brand_Name__c !=null)
            	brandvalues.add(c.customer__r.Brand_Name__c);
            if(c.customer__r.Country__c !=null)
           		countryValues.add(c.customer__r.Country__c);
            filter();
        }
    }
    

    public List<SObject> selectListByName(String objectName,  String additionalFilters)
    {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe()
                                                  .get(objectName).getDescribe().fields.getMap().keySet());
                                                
        String fields = String.join(fieldList,',');
        for(string s : fieldList)
       	 System.debug(s);
        return (List<SObject>)Database.query(
            'SELECT '+fields+' FROM '+objectName+ ' '+additionalFilters
        );
    } 
    
    public void filter()
    {
        if (brandValues.size() > 0 && countryValues.size() >0)
        {
            String clause= '';
            for(String v:brandValues)
            {
                clause=clause+'\''+ v+'\',';
            }
            clause=clause.removeEnd(',') +') and country__c in (\'\',';
            for(String v:countryValues)
            {
                clause=clause+'\''+ v+'\',';
            }
            clause=clause.removeEnd(',');
            
            String query='Select  Model_number__c, price__c, availableQty__c, image__c, name FROM Item__c WHERE Active__c=true and brand__c in ('+clause+') ';
            System.Debug(query);
            activeItems = Database.query(query);
        }
        else if(brandValues.size() > 0 && countryValues.size() ==0)
        {
            String clause= '';
            for(String v:brandValues)
            {
                clause=clause+'\''+ v+'\',';
            }
            clause=clause.removeEnd(',');
            String query='Select  Model_number__c, price__c, availableQty__c, image__c, name FROM Item__c WHERE Active__c=true and brand__c in ('+clause+') ';
            System.Debug(query);
            activeItems = Database.query(query);   
        }
        else if(brandValues.size() == 0 && countryValues.size() >0)
        {
            String clause= '';
            for(String v:countryValues)
            {
                clause=clause+'\''+ v+'\',';
            }
            clause=clause.removeEnd(',');
            String query='Select  Model_number__c, price__c, image__c, availableQty__c, name FROM Item__c WHERE Active__c=true and country__c in (\'\', '+clause+') ';
            System.Debug(query);
            activeItems = Database.query(query);
        }
        else
            activeItems =(List<Item__c> )selectListByName('Item__c', 'where Active__c=true');
    }
    
    
    
    public List<SelectOption> getBrandSelections() {
        brands =[Select id, name from Brand__c order by name];
        brandValues = new String[0];
        
        List<SelectOption> options = new List<SelectOption>();
        for(Brand__c b: brands){
            options.add(new SelectOption(b.id,b.name));
        }
        return options;  
    }
    
     public List<SelectOption> getCountrySelections() {
        countries =[Select id, name from Country__c order by name];
        countryValues = new String[0];
        
        List<SelectOption> options = new List<SelectOption>();
        for(Country__c c: countries){
            options.add(new SelectOption(c.id,c.name));
        }
        return options;  
    }
   
    
}