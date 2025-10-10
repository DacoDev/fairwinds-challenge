from django.shortcuts import render


def home(request):
    """Home page view"""
    context = {
        'title': 'Dale\'s Fairwinds Challenge',
        'message': 'Welcome to the Dale\'s Fairwinds Challenge Site',
    }
    return render(request, 'site/home.html', context)


def about(request):
    """About page view"""
    context = {
        'title': 'About',
    }
    return render(request, 'site/about.html', context)
