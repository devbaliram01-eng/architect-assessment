import { LightningElement, api, wire } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import ChartJS from '@salesforce/resourceUrl/ChartJS';
import getContractorHours from '@salesforce/apex/ContractorHoursController.getContractorHours';

export default class ContractorHoursQuarterComponent extends LightningElement {
    @api recordId;
    chart;
    chartJsInitialized = false;
    chartLoaded = false;
    chartData = [];
    error;

    // Fetch data from Apex
    @wire(getContractorHours, { accountId: '$recordId' })
    wiredPBJ({ data, error }) {
        if (data) {
            this.chartData = data;
            this.tryRenderChart(); // ✅ call safe wrapper, not renderChart directly
        } else if (error) {
            this.error = error;
            console.error('Apex Error:', error);
        }
    }

    renderedCallback() {
        if (this.chartJsInitialized) {
            return;
        }
        this.chartJsInitialized = true;

        loadScript(this, ChartJS)
            .then(() => {
                console.log('Chart.js loaded successfully');
                this.chartLoaded = true;
                this.tryRenderChart(); // now that library is ready, attempt rendering
            })
            .catch(error => {
                console.error('Error loading Chart.js', error);
            });
    }

    // Safe wrapper to make sure both Chart.js and data are ready
    tryRenderChart() {
        if (this.chartLoaded && this.chartData.length > 0) {
            this.renderChart();
        }
    }

    renderChart() {
        const canvas = this.template.querySelector('canvas.lineChart');
        if (!canvas) {
            console.error('Canvas element not found');
            return;
        }

        const ctx = canvas.getContext('2d');
        if (this.chart) {
            this.chart.destroy();
        }

        const labels = this.chartData.map(d => d.quarter);
        const cna = this.chartData.map(d => d.CNA);
        const lpn = this.chartData.map(d => d.LPN);
        const rn  = this.chartData.map(d => d.RN);

        this.chart = new window.Chart(ctx, {
            type: 'line',
            data: {
                labels,
                datasets: [
                    {
                        label: 'CNA Contract Hours',
                        data: cna,
                        borderColor: '#36a2eb',
                        fill: true,
                        tension: 0.4
                    },
                    {
                        label: 'LPN Contract Hours',
                        data: lpn,
                        borderColor: '#ffcd56',
                        fill: true,
                        tension: 0.4
                    },
                    {
                        label: 'RN Contract Hours',
                        data: rn,
                        borderColor: '#ff6384',
                        fill: true,
                        tension: 0.4
                    }
                ]
            },
            options: {
                responsive: true,
                plugins: {
                    title: {
                        display: true,
                        text: 'Quarterly Contractor Hours by Worker Type'
                    },
                    legend: { position: 'bottom' }
                },
                scales: {
                    x: { title: { display: true, text: 'Calendar Quarter' } },
                    y: { title: { display: true, text: 'Contract Hours' } }
                }
            }
        });
    }
}