import { LightningElement, track,wire } from 'lwc';
import ChartJS from '@salesforce/resourceUrl/chartjs';
import { loadScript } from 'lightning/platformResourceLoader';
import getCombinedChart from '@salesforce/apex/Betsson_Competitors_ReportChart_SVC.getCombinedChartPayload';
import get_KAM_Profiles from '@salesforce/apex/Betsson_Competitors_ReportChart_SVC.getKamProfiles';



export default class BarChart extends LightningElement {
    chartInitialized = false;
    chart;

    @track fromDate = this.getPastDate(14); // 7 days ago
    @track toDate = this.getTodayDate();   // today
    @track chartLabels = [];
    @track chartDatasets = [];
    @track showChart = false;
    @track active_KAM_Profiles = [];
    @track selectedProfiles = [];
    @track selectedProfileName = '';
    @track SelectedDateField = 'SystemModstamp';

    get dateFieldOptions() {
        return [
            { label: 'Created Date', value: 'CreatedDate' },
            { label: 'Last Modified Date', value: 'SystemModstamp' }
        ];
    }

    handleDateFieldChange(event) {
        this.SelectedDateField = event.detail.value;
        this.loadChartData();
    }


    @wire(get_KAM_Profiles)
     wiredProfiles({ error, data }) {
        if (data) {
            this.active_KAM_Profiles = data;
            console.log('✅ All profiles:', JSON.stringify(data, null, 2));
        } else if (error) {
            console.error('❌ Error loading profiles:', error);
        }
    } 
   

    recordPickerfilter = {
        criteria: [
            {fieldPath: 'RecordType.DeveloperName',operator: 'eq',value: 'KAM_Profile'},
            {fieldPath: 'Active__c',operator: 'eq',value: true}
        ],
        filterLogic: '1 AND 2'
    };

    // Display KAM__r.Name instead of default Name
    displayInfo = {
        primaryField: 'KAM__r.Name' ,
    };
     matchingInfo = {
     primaryField: { fieldPath: 'Name', mode: 'startsWith' },
     additionalFields: [{ fieldPath: 'KAM_Name__c' }],
   };

    

   handleRecordSelect(event) {
        const selectedRecordId = event.detail.recordId;
        console.log('record id:'+ selectedRecordId);
        // Find the selected profile from allProfiles
        const selectedProfile = this.active_KAM_Profiles.find(p => p.Id === selectedRecordId);

        if (selectedProfile) {
            // Add to selectedProfiles only if not already present
            if (!this.selectedProfiles.find(p => p.Id === selectedProfile.Id)) {
                this.selectedProfiles = [...this.selectedProfiles, selectedProfile];
                console.log('✅ Added profile:', JSON.stringify(selectedProfile, null, 2));
                this.loadChartData();
            }    
        
        }
    }

   handleRemove(event) {
        const recordId = event.target.dataset.id;
        // Remove the profile
        this.selectedProfiles = this.selectedProfiles.filter(p => p.Id !== recordId);
        this.loadChartData();
    }


    renderedCallback() {
        if (this.chartInitialized) return;
        this.chartInitialized = true;

        loadScript(this, ChartJS)
            .then(() => this.loadChartData())
            .catch(error => {
                console.error('ChartJS load error:', error);
            });
    }

    handleFromDate(event) {
        this.fromDate = event.target.value;
        this.loadChartData();
    }

    handleToDate(event) {
        this.toDate = event.target.value;
        this.loadChartData();
    }

    loadChartData() {
        if (!this.fromDate || !this.toDate) return;

        this.showChart = false; // remove chart container
     const selectedProfileIds = this.selectedProfiles.map(profile => profile.Id);
   console.log('selected Profiles:'+selectedProfileIds);
        getCombinedChart({ fromDate: this.fromDate, toDate: this.toDate ,KAM_ProfileIds:selectedProfileIds,selectedDateField: this.SelectedDateField })
            .then(result => {
                this.chartLabels = result.labels;
                this.chartDatasets = result.datasets;

                // Re-render chart container
                 this.showChart = true;
                setTimeout(() => {
                   
                    this.renderChart();
                }, 100);
            })
            .catch(error => {
                console.error('Chart data fetch error:', error);
            });
    }
renderChart() {
    const ctx = this.template.querySelector('canvas').getContext('2d');

    const colors = ['#7d6951', '#30E3E3', '#F227F5', '#82c270', '#47687a', '#6b2e3b', '#ab912e', '#6527F5', '#86baad', '#D4E330'];

    const formattedDatasets = this.chartDatasets.map((ds, index) => {
        const isLine = ds.type === 'line' || ds.label.toLowerCase().includes('contact');
        return {
            label: ds.label,
            data: ds.data,
            type: isLine ? 'line' : 'bar',
            backgroundColor: isLine ? 'transparent' : colors[index % colors.length],
            borderColor: isLine ? '#E9ED11' : undefined,
            borderWidth: isLine ? 0 : undefined,
            fill: true,
            tension: isLine ? 0.4 : undefined,
            pointBackgroundColor: isLine ? '#FF5733' : undefined,
             pointRadius: 15,
             pointStyle: 'circle',
             pointHoverRadius: 20 

        };
    });

    if (this.chart) {
        this.chart.destroy();
    }

    this.chart = new window.Chart(ctx, {
        type: 'bar',
        data: {
            labels: this.chartLabels,
            datasets: formattedDatasets
        },
        options: {
            responsive: false,
            plugins: {
                legend: {
                    position: 'top'
                },
                title: {
                    display: true,
                    text: 'KAM Profile Metrics + Contact Count'
                }
            },
            scales: {
                y: {
                    beginAtZero: true
                }
            }
        }
    });
}

    getTodayDate() {
        const today = new Date();
        return today.toISOString().split('T')[0];
    }

    getPastDate(daysAgo) {
        const past = new Date();
        past.setDate(past.getDate() - daysAgo);
        return past.toISOString().split('T')[0];
    }
    get uniqueChartLabels() {
        return [...new Set(this.chartLabels)];
    }
    get filteredChartDatasets() {
        return this.chartDatasets.filter(ds => !ds.label.toLowerCase().includes('contact'));
    }

}