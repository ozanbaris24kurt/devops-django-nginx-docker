from django.contrib import admin
from django.urls import path
from content import views as content_views

urlpatterns = [
    path('admin/', admin.site.urls),
    path('', blog_views.index, name='index'),
    path('p/<slug:slug>/', blog_views.post_detail, name='post_detail'),
]
